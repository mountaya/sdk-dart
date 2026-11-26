import 'dart:math' as math;

import '../../format/rules/power_of_ten.dart';
import '../../units/contracts/length_unit.dart';
import '../../units/contracts/unit_length.dart';
import '../../units/rules/convert_length.dart';
import '../../units/rules/format_measurement.dart';
import '../contracts/distance_tick.dart';

/// How many stops a distance axis is labelled at where its caller asks for no
/// other count, the `defaultTarget` `geo/distance-ticks.json` declares.
const int defaultDistanceTickCount = 6;

/// The three decades between a kilometer and a meter.
const int _metersDecades = 3;

/// The stops a distance axis over the range [from] to [to], in meters, is
/// labelled at, on the 1, 2, 5 lattice of the reader's distance unit
/// (`geo.profile.distance-ticks`): kilometers for a metric [length], miles for
/// an imperial one, in the wire's own vocabulary.
///
/// A range given backwards is read in order.
///
/// The step is the range's span in that unit over [target], the stop count
/// asked for, brought to one, two or five times a power of ten: the smallest
/// of those at least the rough step, a normalised step above 5 becoming ten,
/// the next decade up. Every multiple of the step within the range is a stop,
/// with its value in the display unit, its position in meters and the
/// fraction digits its label needs, the negated exponent of the step and never
/// under zero. A metric stop's meters are the same lattice three decades up,
/// so a kilometer stop lands on a whole count of meters.
///
/// A range of no width, or a [target] under one, has no stops; so has a range
/// that is no finite number, or one too narrow for a double to hold its step,
/// and the stops end where a double can count no further multiple. A system
/// other than imperial reads as metric.
List<DistanceTick> distanceTicks(
  double from,
  double to,
  UnitLength length, {
  int target = defaultDistanceTickCount,
}) {
  final imperial = isImperial(length);
  final unitMeters = convertLength(
    1,
    imperial ? LengthUnit.mile : LengthUnit.kilometer,
    LengthUnit.meter,
  );
  final low = math.min(from, to) / unitMeters;
  final high = math.max(from, to) / unitMeters;
  final span = high - low;
  if (!(span > 0) || !span.isFinite || target < 1) return const [];

  final rough = span / target;
  var exponent = (math.log(rough) / math.ln10).floor();
  // Held to the decade the rough step is in, whatever the platform's
  // logarithm rounds to.
  while (_scaled(1, exponent) > rough) {
    exponent -= 1;
  }
  while (_scaled(1, exponent + 1) <= rough) {
    exponent += 1;
  }
  final normalized = exponent >= 0
      ? rough / powerOfTen(exponent)
      : rough * powerOfTen(-exponent);
  var mantissa = normalized > 5
      ? 10.0
      : normalized > 2
      ? 5.0
      : normalized > 1
      ? 2.0
      : 1.0;
  // Ten is one, a decade up, so the fraction digits read off the exponent
  // alone.
  if (mantissa == 10) {
    mantissa = 1;
    exponent += 1;
  }
  final step = _scaled(mantissa, exponent);
  if (!(step > 0)) return const [];
  final fractionDigits = math.max(0, -exponent);

  final ticks = <DistanceTick>[];
  var count = (low / step).ceilToDouble();
  while (true) {
    final value = _scaled(count * mantissa, exponent);
    if (!(value <= high)) break;
    final meters = imperial
        ? value * unitMeters
        : _scaled(count * mantissa, exponent + _metersDecades);
    ticks.add(
      DistanceTick(
        value: value,
        meters: meters,
        fractionDigits: fractionDigits,
      ),
    );
    // Past 2^53 a double counts no further multiple, and the next stop would
    // be this one again.
    final next = count + 1;
    if (next == count) break;
    count = next;
  }
  return ticks;
}

/// [mantissa] times ten to [exponent], divided by the exact power where the
/// exponent is negative.
double _scaled(double mantissa, int exponent) => exponent >= 0
    ? mantissa * powerOfTen(exponent)
    : mantissa / powerOfTen(-exponent);
