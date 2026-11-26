import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

UnitPreferences _units(String language) => UnitPreferences(language: language);

/// `geo.format.altitude-range` states English and French ranges and an English
/// approximation; these hold the French approximation, the five other languages
/// Geo's range table holds and a bound below zero, as `CONTRACT-GAPS.md` answers
/// them: CLDR 48 as ICU 78.3 writes it, the native SDKs' table value for value.
void main() {
  test(
    'French writes an approximate band with CLDR\'s sign, U+2243, before the figure',
    () {
      expect(
        formatAltitudeRange(999.6, 1000.4, _units('fr')),
        '\u22431\u202f000\u202fm',
      );
    },
  );

  test('each language of the table writes its own separator', () {
    expect(formatAltitudeRange(1035, 1850, _units('de')), '1.035\u20131.850 m');
    expect(formatAltitudeRange(1035, 1850, _units('es')), '1035-1850 m');
    expect(formatAltitudeRange(435, 850, _units('it')), '435-850 m');
    expect(formatAltitudeRange(1035, 1850, _units('ja')), '1,035\uff5e1,850 m');
    expect(formatAltitudeRange(1035, 1850, _units('zh')), '1,035-1,850\u7c73');
  });

  test('each language of the table writes its own approximation', () {
    expect(formatAltitudeRange(-430, -430, _units('de')), '\u2248-430 m');
    expect(formatAltitudeRange(435, 435, _units('es')), '~435 m');
    expect(formatAltitudeRange(435, 435, _units('it')), '~435 m');
    expect(formatAltitudeRange(435, 435, _units('ja')), '\u7d04435 m');
    expect(formatAltitudeRange(435, 435, _units('zh')), '~435\u7c73');
  });

  test('a first bound below zero stands apart from the separator', () {
    expect(formatAltitudeRange(-3, 1200, _units('en')), '-3 \u2013 1,200 m');
    expect(formatAltitudeRange(-3, 1200, _units('ja')), '-3 \uff5e 1,200 m');
    expect(formatAltitudeRange(3, -1200, _units('en')), '3\u2013-1,200 m');
    // A bound that rounds to zero reads as zero, whatever its sign.
    expect(formatAltitudeRange(-0.4, 0.4, _units('en')), '~0 m');
  });
}
