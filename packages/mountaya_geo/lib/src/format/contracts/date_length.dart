/// How much of a date a reader is shown, as the four lengths the locale
/// services name a date by: the locale's own date styles, which
/// `java.text.DateFormat` and Foundation's `DateFormatter.Style` name alike.
///
/// The fields, their order, their words and their digits are each the
/// locale's own: each length is the locale's date pattern of that style, as
/// CLDR states it and `package:intl` carries it, so a length writes what ICU
/// writes for it. A date written with a time of day, at a `TimeLength`, is
/// joined as the locale joins a date of this length and a time.
enum DateLength {
  /// The short style, digits alone in most languages: `3/14/26` in American
  /// English and `14.03.26` in German.
  short,

  /// The medium style, the month abbreviated where the language abbreviates it
  /// and digits where it does not: `Mar 14, 2026` in American English and
  /// `14.03.2026` in German.
  medium,

  /// The long style, the month in words: `March 14, 2026` in American English
  /// and `14 mars 2026` in French.
  long,

  /// The full style, the weekday and the month in words:
  /// `Saturday, March 14, 2026` in American English.
  full,
}
