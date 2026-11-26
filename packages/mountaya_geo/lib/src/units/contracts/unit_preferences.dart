import 'package:meta/meta.dart';

import 'unit_length.dart';
import 'unit_pace.dart';
import 'unit_slope.dart';
import 'unit_temperature.dart';

/// How a reader wants measurements stated: the language they read, and four
/// preferences the wire carries, each independent of the others.
///
/// Every formatter reads its own: an imperial length beside a Celsius scale
/// renders its temperatures in Celsius, since temperature is never derived
/// from length. Each preference is the wire's own vocabulary, [UnitLength],
/// [UnitPace], [UnitSlope] and [UnitTemperature], so a value written as text
/// is refused where it is compiled rather than read as a default. A value the
/// contract adds after this build, or one stored before it, reads as the
/// default its formatter names: an unknown system is metric, an unknown pace
/// per time, an unknown slope unit degrees and an unknown scale Celsius, so a
/// formatter states it rather than failing.
@immutable
final class UnitPreferences {
  /// The preferences of a reader of [language], each other preference the
  /// wire's default where it is not given.
  const UnitPreferences({
    required this.language,
    this.length = UnitLength.metric,
    this.pace = UnitPace.perTime,
    this.slope = UnitSlope.degrees,
    this.temperature = UnitTemperature.celsius,
  });

  /// The reader's language, a BCP 47 language tag such as `fr-CA`: it chooses
  /// the digits, the decimal mark and the words around a number.
  ///
  /// An underscore parts subtags as a hyphen does, and a value that is no
  /// language tag reads as English. Always the caller's, never a platform's
  /// default.
  final String language;

  /// The measurement system lengths are stated in, `metric` (kilometers and
  /// meters) or `imperial` (miles and feet).
  final UnitLength length;

  /// Whether a travel rate is stated per time, `per-time` (`km/h`), or per
  /// distance, `per-distance` (`min/km`).
  final UnitPace pace;

  /// Whether a slope is stated in `degrees` or as a `percentage` grade.
  final UnitSlope slope;

  /// The scale a temperature is stated in, `celsius` or `fahrenheit`.
  final UnitTemperature temperature;

  /// These preferences with the ones given changed and every other as it is.
  UnitPreferences copyWith({
    String? language,
    UnitLength? length,
    UnitPace? pace,
    UnitSlope? slope,
    UnitTemperature? temperature,
  }) => UnitPreferences(
    language: language ?? this.language,
    length: length ?? this.length,
    pace: pace ?? this.pace,
    slope: slope ?? this.slope,
    temperature: temperature ?? this.temperature,
  );

  @override
  bool operator ==(Object other) =>
      other is UnitPreferences &&
      other.language == language &&
      other.length == length &&
      other.pace == pace &&
      other.slope == slope &&
      other.temperature == temperature;

  @override
  int get hashCode => Object.hash(language, length, pace, slope, temperature);

  @override
  String toString() =>
      'UnitPreferences(language: $language, length: $length, pace: $pace, '
      'slope: $slope, temperature: $temperature)';
}
