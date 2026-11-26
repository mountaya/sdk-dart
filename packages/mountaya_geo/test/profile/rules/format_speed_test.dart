import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A reader of [language] who reads distances in [length] and rates in
/// [pace].
UnitPreferences _units(
  String language, {
  UnitLength length = UnitLength.metric,
  UnitPace pace = UnitPace.perTime,
}) => UnitPreferences(language: language, length: length, pace: pace);

/// CONTRACT-GAPS, `geo.profile.unit-formatting`: where a pace's label comes
/// from, the digits of its clock, and English's rate, which no case states in a
/// language whose digits are not Latin.
void main() {
  test('a pace\'s label is its language\'s own unit pattern', () {
    const perDistance = UnitPace.perDistance;
    const imperial = UnitLength.imperial;
    expect(
      formatSpeed(4.5, _units('en', length: imperial, pace: perDistance)),
      '21:27 min/mi',
    );
    expect(
      formatSpeed(4.5, _units('de', length: imperial, pace: perDistance)),
      '21:27 Min./mi',
    );
    expect(
      formatSpeed(4.5, _units('ja', pace: perDistance)),
      '13:20 \u5206/km',
    );
  });

  test('a pace\'s clock is Latin in every language, where a rate takes the '
      'locale\'s digits', () {
    for (final language in ['fa', 'bn', 'ar-EG']) {
      expect(
        formatSpeed(4.5, _units(language, pace: UnitPace.perDistance)),
        '13:20 min/km',
        reason: language,
      );
    }
    expect(formatSpeed(4.5, _units('fa')), '\u06f4\u066b\u06f5 km/h');
    expect(formatSpeed(4.5, _units('ar-EG')), '\u0664\u066b\u0665 km/h');
  });

  test('English writes a rate in miles as mph', () {
    expect(
      formatSpeed(4.5, _units('en', length: UnitLength.imperial)),
      '2.8 mph',
    );
  });
}
