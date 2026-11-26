import '../../format/rules/primary_language.dart';

/// How one language writes a number with each unit a measurement is stated in:
/// `{0}` stands for the number, written by `package:intl`.
///
/// The patterns are the short ones, and the narrow ones for an hour and a
/// minute of a duration, which is how `2h 35m` reads in English. `package:intl`
/// formats no unit, so the patterns are this table, the contract's
/// `unitPatterns` and `minimumGroupingDigits` as `geo/unit-formatting.json`
/// states them, value for value, for the seven languages the contract's
/// `Locales` is keyed by. Each is CLDR 48's, as ICU 78 carries it and as
/// `Intl.NumberFormat` writes it, with the space each language puts between a
/// number and its unit: none, a space, a no-break space or a narrow no-break
/// space. [minimumGroupingDigits] is CLDR's too: a language of 2 groups no
/// number under 10,000, so 1531 is `1531` in Spanish and Italian and 15,310 is
/// `15.310`.
final class UnitPatterns {
  /// The patterns of one language.
  const UnitPatterns({
    required this.kilometer,
    required this.mile,
    required this.meter,
    required this.foot,
    required this.centimeter,
    required this.inch,
    required this.percent,
    required this.kilometerPerHour,
    required this.milePerHour,
    required this.minutePerKilometer,
    required this.minutePerMile,
    required this.celsius,
    required this.fahrenheit,
    required this.hour,
    required this.minute,
    required this.minimumGroupingDigits,
  });

  /// A number of kilometers.
  final String kilometer;

  /// A number of miles.
  final String mile;

  /// A number of meters.
  final String meter;

  /// A number of feet.
  final String foot;

  /// A number of centimeters.
  final String centimeter;

  /// A number of inches.
  final String inch;

  /// A percentage.
  final String percent;

  /// A rate in kilometers per hour.
  final String kilometerPerHour;

  /// A rate in miles per hour.
  final String milePerHour;

  /// A pace in minutes per kilometer.
  final String minutePerKilometer;

  /// A pace in minutes per mile.
  final String minutePerMile;

  /// A temperature in degrees Celsius.
  final String celsius;

  /// A temperature in degrees Fahrenheit.
  final String fahrenheit;

  /// The hours of a duration.
  final String hour;

  /// The minutes of a duration.
  final String minute;

  /// The fewest digits the first group of a grouped number holds.
  final int minimumGroupingDigits;
}

/// The English row, which a language outside the table writes.
const UnitPatterns _english = UnitPatterns(
  kilometer: '{0} km',
  mile: '{0} mi',
  meter: '{0} m',
  foot: '{0} ft',
  centimeter: '{0} cm',
  inch: '{0} in',
  percent: '{0}%',
  kilometerPerHour: '{0} km/h',
  milePerHour: '{0} mph',
  minutePerKilometer: '{0} min/km',
  minutePerMile: '{0} min/mi',
  celsius: '{0}°C',
  fahrenheit: '{0}°F',
  hour: '{0}h',
  minute: '{0}m',
  minimumGroupingDigits: 1,
);

/// The table, by primary language subtag.
const Map<String, UnitPatterns> _unitPatternsByLanguage = {
  'de': UnitPatterns(
    kilometer: '{0} km',
    mile: '{0} mi',
    meter: '{0} m',
    foot: '{0} ft',
    centimeter: '{0} cm',
    inch: '{0} in',
    percent: '{0} %',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mi/h',
    minutePerKilometer: '{0} Min./km',
    minutePerMile: '{0} Min./mi',
    celsius: '{0} °C',
    fahrenheit: '{0} °F',
    hour: '{0}h',
    minute: '{0} Min.',
    minimumGroupingDigits: 1,
  ),
  'en': _english,
  'es': UnitPatterns(
    kilometer: '{0} km',
    mile: '{0} mi',
    meter: '{0} m',
    foot: '{0} ft',
    centimeter: '{0} cm',
    inch: '{0} in',
    percent: '{0} %',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mi/h',
    minutePerKilometer: '{0} min/km',
    minutePerMile: '{0} min/mi',
    celsius: '{0} °C',
    fahrenheit: '{0} °F',
    hour: '{0}h',
    minute: '{0}min',
    minimumGroupingDigits: 2,
  ),
  'fr': UnitPatterns(
    kilometer: '{0} km',
    mile: '{0} mi',
    meter: '{0} m',
    foot: '{0} pi',
    centimeter: '{0} cm',
    inch: '{0} po',
    percent: '{0} %',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mi/h',
    minutePerKilometer: '{0} min/km',
    minutePerMile: '{0} min/mi',
    celsius: '{0} °C',
    fahrenheit: '{0} °F',
    hour: '{0}h',
    minute: '{0}min',
    minimumGroupingDigits: 1,
  ),
  'it': UnitPatterns(
    kilometer: '{0} km',
    mile: '{0} mi',
    meter: '{0} m',
    foot: '{0} ft',
    centimeter: '{0} cm',
    inch: '{0} in',
    percent: '{0}%',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mi/h',
    minutePerKilometer: '{0} min/km',
    minutePerMile: '{0} min/mi',
    celsius: '{0} °C',
    fahrenheit: '{0} °F',
    hour: '{0}h',
    minute: '{0}min',
    minimumGroupingDigits: 2,
  ),
  'ja': UnitPatterns(
    kilometer: '{0} km',
    mile: '{0} mi',
    meter: '{0} m',
    foot: '{0} ft',
    centimeter: '{0} cm',
    inch: '{0} in',
    percent: '{0}%',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mph',
    minutePerKilometer: '{0} 分/km',
    minutePerMile: '{0} 分/mi',
    celsius: '{0}°C',
    fahrenheit: '{0}°F',
    hour: '{0}h',
    minute: '{0}m',
    minimumGroupingDigits: 1,
  ),
  'zh': UnitPatterns(
    kilometer: '{0}公里',
    mile: '{0}英里',
    meter: '{0}米',
    foot: '{0}英尺',
    centimeter: '{0}厘米',
    inch: '{0}英寸',
    percent: '{0}%',
    kilometerPerHour: '{0} km/h',
    milePerHour: '{0} mi/h',
    minutePerKilometer: '{0}分钟/公里',
    minutePerMile: '{0}分钟/英里',
    celsius: '{0}°C',
    fahrenheit: '{0}°F',
    hour: '{0}小时',
    minute: '{0}分钟',
    minimumGroupingDigits: 1,
  ),
};

/// The patterns of [language], read by its primary subtag without regard to
/// case, as a label language is read: `fr-CA` writes French patterns and `frr`
/// does not.
///
/// A language the table holds none for writes English ones, its digits still
/// the locale's own.
UnitPatterns unitPatterns(String language) =>
    _unitPatternsByLanguage[primaryLanguage(language)] ?? _english;
