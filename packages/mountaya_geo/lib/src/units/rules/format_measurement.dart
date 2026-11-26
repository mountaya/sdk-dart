import '../../format/rules/is_grouped.dart';
import '../../format/rules/language_tag.dart';
import '../../format/rules/locale_number_text.dart';
import '../../format/rules/round_half_away_from_zero.dart';
import '../contracts/unit_length.dart';
import 'unit_patterns.dart';

/// What stands for the number in a unit pattern.
const String numberPlaceholder = '{0}';

/// [value] in the reader's [language], rounded to [fractionDigits] places half
/// away from zero on its decimal value, written by `package:intl`, and set in
/// [pattern] where it holds [numberPlaceholder].
///
/// [minimumFractionDigits] places are always written, so a figure stated to
/// one place reads `1.0`. The rounding is done before `package:intl` sees the
/// value, so the figure is the same in every SDK, and a value that rounds to
/// zero is +0, stated with no sign. The number is grouped as [patterns] says
/// the language groups it (`isGrouped`): a language whose minimum grouping
/// digits are 2 writes no separator under 10,000. Where the table groups it,
/// the locale's own minimum still applies, as `localeNumberText` reads it, so
/// a language outside the table, Polish, writes 1531 as `1531`.
String formatMeasurement(
  double value,
  int fractionDigits,
  String pattern,
  String language, {
  UnitPatterns? patterns,
  int minimumFractionDigits = 0,
}) {
  final rows = patterns ?? unitPatterns(language);
  final rounded = roundHalfAwayFromZero(value, fractionDigits);
  return pattern.replaceAll(
    numberPlaceholder,
    localeNumberText(
      rounded,
      languageTag(language),
      fractionDigits: fractionDigits,
      grouping: isGrouped(rounded, rows.minimumGroupingDigits),
      minimumFractionDigits: minimumFractionDigits,
    ),
  );
}

/// Whether [length], a measurement system in the wire's own vocabulary, asks
/// for the imperial system; any other system reads as metric.
bool isImperial(UnitLength length) => length == UnitLength.imperial;
