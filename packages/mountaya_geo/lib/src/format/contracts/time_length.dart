/// How much of a time of day a reader is shown, as the two lengths the locale
/// services name a time by that name no zone: the locale's own short and
/// medium time styles, which `java.text.DateFormat` and Foundation's
/// `DateFormatter.Style` name alike.
///
/// The fields, their order, their words, their digits and the hour cycle are
/// each the locale's own: each length is the locale's time pattern of that
/// style, as CLDR states it and `package:intl` carries it, so a length writes
/// what ICU writes for it, on the locale's 12- or 24-hour clock whatever clock
/// the device is set to. There is no long or full length: those styles name
/// the zone, which `package:intl` writes as nothing.
enum TimeLength {
  /// The short style, the hour and the minute: `13:00` in German and
  /// `오후 1:00` in Korean.
  short,

  /// The medium style, the second too: `13:00:00` in German and `9:00:00` in
  /// Japanese.
  medium,
}
