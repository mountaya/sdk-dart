import 'package:intl/intl.dart';

import '../engines/formatter_cache.dart';
import 'is_grouped.dart';
import 'language_tag.dart';
import 'minimum_grouping_digits_of.dart';

/// [value] written by `package:intl` for [languageTag]: its digits, its
/// decimal mark, its minus sign and, where [grouping] asks for them, its
/// grouping separators, with no fraction digit past [fractionDigits] and none
/// it does not need beyond [minimumFractionDigits].
///
/// Where grouping is asked, the locale's own minimum grouping digits apply,
/// CLDR's, which `package:intl` does not carry (`minimumGroupingDigitsOf`):
/// 1531 is `1,531` in English and `1531` in Polish and Spanish, which group
/// from 10,000. The value arrives already rounded to [fractionDigits] places by
/// `roundHalfAwayFromZero`, so `package:intl` writes it and decides nothing.
/// The locale is always the one named, never `Intl.defaultLocale`; a tag
/// `package:intl` holds no data for is written in the symbols of its language,
/// then of English, and grouped from the minimum CLDR states for the tag
/// itself, by its language and region, so `es-AR` is written in Spanish's
/// symbols and grouped from 1,000, as Argentine Spanish is.
String localeNumberText(
  double value,
  String languageTag, {
  required int fractionDigits,
  required bool grouping,
  int minimumFractionDigits = 0,
}) {
  final minimum = minimumFractionDigits > fractionDigits
      ? fractionDigits
      : minimumFractionDigits;
  final writer = FormatterCache.shared.read<_NumberWriter>(
    'number|$languageTag|$fractionDigits|$minimum|$grouping',
    () => _NumberWriter.of(
      languageTag,
      fractionDigits: fractionDigits,
      minimumFractionDigits: minimum,
      grouping: grouping,
    ),
  );
  return writer.write(value);
}

/// How one locale writes a number at one shape: with the formatter that
/// groups, where grouping is asked and the number reaches the locale's minimum
/// grouping digits, and with the one that does not otherwise.
final class _NumberWriter {
  _NumberWriter(this._grouped, this._ungrouped, this._minimumGroupingDigits);

  /// The writer of [languageTag]'s locale, as `package:intl` resolves it, at
  /// the shape the other arguments name.
  factory _NumberWriter.of(
    String languageTag, {
    required int fractionDigits,
    required int minimumFractionDigits,
    required bool grouping,
  }) {
    final locale =
        Intl.verifiedLocale(
          languageTag,
          NumberFormat.localeExists,
          onFailure: (_) => fallbackLanguage,
        ) ??
        fallbackLanguage;
    NumberFormat format({required bool grouped}) {
      final built = NumberFormat.decimalPattern(locale)
        ..maximumFractionDigits = fractionDigits
        ..minimumFractionDigits = minimumFractionDigits;
      if (!grouped) built.turnOffGrouping();
      return built;
    }

    return _NumberWriter(
      grouping ? format(grouped: true) : null,
      format(grouped: false),
      minimumGroupingDigitsOf(languageTag),
    );
  }

  /// The formatter that groups, `null` where grouping is not asked.
  final NumberFormat? _grouped;

  /// The formatter that never groups.
  final NumberFormat _ungrouped;

  /// The locale's minimum grouping digits, CLDR's.
  final int _minimumGroupingDigits;

  /// [value] in the locale's digits, grouped where grouping is asked and
  /// [value] reaches the locale's minimum grouping digits.
  String write(double value) {
    final grouped = _grouped;
    return grouped != null && isGrouped(value, _minimumGroupingDigits)
        ? grouped.format(value)
        : _ungrouped.format(value);
  }
}
