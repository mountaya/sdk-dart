import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';
import 'split_duration.dart';

/// A duration of [seconds] stated for the reader [units] describes, as the
/// whole hours and the minutes `splitDuration` splits it into, each with the
/// language's narrow hour and minute, joined by a space
/// (`geo.profile.unit-formatting`): 9,320 s is `2h 35m` in English.
///
/// A whole number of hours drops the minutes, `2h`, and a duration under an
/// hour states its minutes alone, `1m`. The empty string for a duration that
/// is missing, zero, negative or no finite number, and for one under thirty
/// seconds, which rounds to no minute: printing a zero is a claim, not an
/// absence. Only the language of [units] is read.
String formatDuration(double? seconds, UnitPreferences units) {
  final split = splitDuration(seconds);
  if (split == null) return '';
  final patterns = unitPatterns(units.language);
  final minutes = formatMeasurement(
    split.minutes.toDouble(),
    0,
    patterns.minute,
    units.language,
    patterns: patterns,
  );
  if (split.hours == 0) return split.minutes == 0 ? '' : minutes;
  final hours = formatMeasurement(
    split.hours.toDouble(),
    0,
    patterns.hour,
    units.language,
    patterns: patterns,
  );
  return split.minutes == 0 ? hours : '$hours $minutes';
}
