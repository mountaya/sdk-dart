import '../contracts/duration_unit.dart';
import 'scale_by_ratio.dart';

const int _second = 1000;
const int _minute = 60 * _second;
const int _hour = 60 * _minute;

/// [value] converted from one duration unit to another through the whole
/// number of milliseconds each holds, a day being 86,400 s
/// (`geo.units.convert`).
///
/// Nothing is clamped, and a value that is not finite converts to itself.
double convertDuration(double value, DurationUnit from, DurationUnit to) =>
    scaleByRatio(value, milliseconds(from), milliseconds(to));

/// The length of [unit] in whole milliseconds.
int milliseconds(DurationUnit unit) => switch (unit) {
  DurationUnit.day => 24 * _hour,
  DurationUnit.hour => _hour,
  DurationUnit.millisecond => 1,
  DurationUnit.minute => _minute,
  DurationUnit.second => _second,
};
