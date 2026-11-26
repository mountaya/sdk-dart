import '../../format/rules/round_half_away_from_zero.dart';
import '../contracts/length_unit.dart';
import '../contracts/unit_preferences.dart';
import 'convert_length.dart';
import 'format_measurement.dart';
import 'range_patterns.dart';
import 'unit_patterns.dart';

/// The placeholder of a range pattern's second number.
const String _secondNumberPlaceholder = '{1}';

/// An altitude band, its lowest altitude [min] and its highest [max] in
/// meters, stated as one range in the reader's elevation unit, meters or feet
/// as [units]' `length` asks, each bound whole (`geo.format.altitude-range`):
/// `1,035–1,850 m` in English and `1 035–1 850 m` in French, the bounds in the
/// order given.
///
/// The range is the language's own, never two figures joined by hand: the
/// separator and the approximation are its range patterns, the numbers its
/// digits and grouping, written as `formatElevation` writes each, and the unit
/// is stated once, after the range. Two bounds written alike read as that
/// figure, approximately, `~1,000 m`, a bound that rounds to zero read as zero
/// whatever its sign; and a band whose first bound is below zero takes a space
/// either side of the separator, so the sign stands apart from it. The empty
/// string where either bound is missing or no finite number, so a caller
/// renders the answer as it is.
String formatAltitudeRange(double? min, double? max, UnitPreferences units) {
  if (min == null || max == null || !min.isFinite || !max.isFinite) return '';
  final patterns = unitPatterns(units.language);
  final imperial = isImperial(units.length);
  final wholes = [
    for (final meters in [min, max])
      roundHalfAwayFromZero(
        imperial
            ? convertLength(meters, LengthUnit.meter, LengthUnit.foot)
            : meters,
        0,
      ),
  ];
  final bounds = [
    for (final whole in wholes)
      formatMeasurement(
        whole,
        0,
        numberPlaceholder,
        units.language,
        patterns: patterns,
      ),
  ];
  final range = rangePatterns(units.language);
  final String text;
  if (bounds[0] == bounds[1]) {
    text = range.approximately.replaceAll(numberPlaceholder, bounds[0]);
  } else {
    text = (wholes[0] < 0 ? _spaced(range.range) : range.range)
        .replaceAll(numberPlaceholder, bounds[0])
        .replaceAll(_secondNumberPlaceholder, bounds[1]);
  }
  return (imperial ? patterns.foot : patterns.meter).replaceAll(
    numberPlaceholder,
    text,
  );
}

/// A range [pattern] with a space either side of its separator, where it has
/// none there.
String _spaced(String pattern) {
  final first = pattern.indexOf(numberPlaceholder);
  final second = pattern.indexOf(_secondNumberPlaceholder);
  final separatorStart = first + numberPlaceholder.length;
  if (first < 0 || second < 0 || separatorStart > second) return pattern;
  var separator = pattern.substring(separatorStart, second);
  if (separator.isEmpty || !_isWhiteSpace(separator.codeUnitAt(0))) {
    separator = ' $separator';
  }
  if (!_isWhiteSpace(separator.codeUnitAt(separator.length - 1))) {
    separator = '$separator ';
  }
  return pattern.substring(0, separatorStart) +
      separator +
      pattern.substring(second);
}

/// Whether [unit] is a character of Unicode's `White_Space` property.
bool _isWhiteSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0D) ||
    unit == 0x20 ||
    unit == 0x85 ||
    unit == 0xA0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200A) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202F ||
    unit == 0x205F ||
    unit == 0x3000;
