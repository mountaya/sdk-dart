/// Each preference is the wire's own vocabulary, so a value written as text is
/// refused where it is compiled; these hold the defaults, the aliases and what
/// a value the contract adds later reads as.
library;

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test("the defaults are the wire's", () {
    const preferences = UnitPreferences(language: 'en');
    expect(preferences.length, UnitLength.metric);
    expect(preferences.pace, UnitPace.perTime);
    expect(preferences.slope, UnitSlope.degrees);
    expect(preferences.temperature, UnitTemperature.celsius);
  });

  test("Geo's names are the printed types", () {
    const UnitLength fromGeo = UnitLength.imperial;
    const rest_schema.UnitLength fromWire = fromGeo;
    expect(fromWire, rest_schema.UnitLength.imperial);
    expect(rest_schema.UnitPace.fromJson('per-distance'), UnitPace.perDistance);
  });

  test('copyWith changes the preferences given, and no other', () {
    const preferences = UnitPreferences(language: 'en');
    final changed = preferences.copyWith(
      length: UnitLength.imperial,
      temperature: UnitTemperature.fahrenheit,
    );
    expect(changed.length, UnitLength.imperial);
    expect(changed.temperature, UnitTemperature.fahrenheit);
    expect(changed.pace, preferences.pace);
    expect(changed.slope, preferences.slope);
    expect(changed, isNot(preferences));
    expect(
      changed.copyWith(
        length: UnitLength.metric,
        temperature: UnitTemperature.celsius,
      ),
      preferences,
    );
  });

  test('a value the contract adds later reads as the default', () {
    const later = UnitPreferences(
      language: 'en',
      length: UnitLength('nautical'),
    );
    const metric = UnitPreferences(language: 'en');
    expect(formatDistance(1500, later), formatDistance(1500, metric));
  });
}
