import 'language_tag.dart';
import 'locale_number_text.dart';
import 'round_half_away_from_zero.dart';

/// [value] written for a reader of [locale], a BCP 47 language tag such as
/// `ar-EG`, through `package:intl` (`geo.format.locale-services`).
///
/// The locale's own digits, decimal mark, minus sign and grouping are used,
/// never digits assembled by hand, which are Latin digits by construction:
/// 1531 is `1,531` in American English and `١٬٥٣١` in Egyptian Arabic. The
/// value is rounded to [maximumFractionDigits] places, half away from zero on
/// its decimal value, before `package:intl` sees it, and written with no
/// fraction digit it does not need: 24.3 to one place is `24,3` in French. The
/// places are read within 0 and 20. An underscore in [locale] parts subtags as
/// a hyphen does, and a value that is no language tag reads as English. A
/// value that is no finite number is the empty string.
String formatNumber(
  double value,
  String locale, {
  int maximumFractionDigits = 3,
}) {
  if (!value.isFinite) return '';
  final digits = maximumFractionDigits.clamp(0, maxFractionDigits);
  return localeNumberText(
    roundHalfAwayFromZero(value, digits),
    languageTag(locale),
    fractionDigits: digits,
    grouping: true,
  );
}
