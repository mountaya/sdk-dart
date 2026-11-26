import '../contracts/duration_unit.dart';
import '../contracts/length_unit.dart';
import '../contracts/speed_unit.dart';
import 'convert_duration.dart';
import 'convert_length.dart';
import 'invert_by_ratio.dart';
import 'scale_by_ratio.dart';

/// [value] converted from one speed unit to another (`geo.units.convert`).
///
/// A rate is its length over its time and a pace its time over its length,
/// each through the exact values of its parts, so a conversion between two of
/// one form scales by the ratio of the parts and one across the forms takes the
/// reciprocal: 4.5 km/h is 13.333 minutes per kilometer. A rate of zero is a
/// pace of infinity and a pace of zero a rate of infinity, as the division
/// answers; nothing is clamped.
double convertSpeed(double value, SpeedUnit from, SpeedUnit to) {
  final sourceLength = tenthsOfMillimeter(_length(from));
  final sourceTime = milliseconds(_time(from));
  final targetLength = tenthsOfMillimeter(_length(to));
  final targetTime = milliseconds(_time(to));
  final fromPace = _isPace(from);
  final toPace = _isPace(to);
  if (fromPace && toPace) {
    return scaleByRatio(
      value,
      sourceTime * targetLength,
      sourceLength * targetTime,
    );
  }
  if (!fromPace && !toPace) {
    return scaleByRatio(
      value,
      sourceLength * targetTime,
      sourceTime * targetLength,
    );
  }
  if (fromPace) {
    return invertByRatio(
      value,
      sourceLength * targetTime,
      sourceTime * targetLength,
    );
  }
  return invertByRatio(
    value,
    sourceTime * targetLength,
    sourceLength * targetTime,
  );
}

bool _isPace(SpeedUnit unit) =>
    unit == SpeedUnit.minutePerKilometer || unit == SpeedUnit.minutePerMile;

LengthUnit _length(SpeedUnit unit) => switch (unit) {
  SpeedUnit.kilometerPerHour ||
  SpeedUnit.minutePerKilometer => LengthUnit.kilometer,
  SpeedUnit.meterPerSecond => LengthUnit.meter,
  SpeedUnit.milePerHour || SpeedUnit.minutePerMile => LengthUnit.mile,
};

DurationUnit _time(SpeedUnit unit) => switch (unit) {
  SpeedUnit.kilometerPerHour || SpeedUnit.milePerHour => DurationUnit.hour,
  SpeedUnit.meterPerSecond => DurationUnit.second,
  SpeedUnit.minutePerKilometer ||
  SpeedUnit.minutePerMile => DurationUnit.minute,
};
