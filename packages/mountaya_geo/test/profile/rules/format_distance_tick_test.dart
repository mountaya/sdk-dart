import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `formatDistanceTick` has no fixture of its own: `geo.profile.distance-ticks`
/// proves the stops and `geo.profile.unit-formatting` the patterns, and these
/// cases hold the two together as the native SDKs' tests do.
void main() {
  const metric = UnitPreferences(language: 'en');
  const imperial = UnitPreferences(language: 'en', length: UnitLength.imperial);

  test('a stop keeps the fraction digits it needs, zeros included', () {
    expect(
      formatDistanceTick(
        const DistanceTick(value: 0.5, meters: 500, fractionDigits: 1),
        metric,
      ),
      '0.5 km',
    );
    expect(
      formatDistanceTick(
        const DistanceTick(value: 1, meters: 1000, fractionDigits: 1),
        metric,
      ),
      '1.0 km',
      reason: 'a stop beside 0.5 km reads as a different number',
    );
    expect(
      formatDistanceTick(
        const DistanceTick(value: 0.25, meters: 250, fractionDigits: 2),
        metric,
      ),
      '0.25 km',
    );
  });

  test('a whole step reads whole', () {
    expect(
      formatDistanceTick(
        const DistanceTick(value: 5, meters: 5000, fractionDigits: 0),
        metric,
      ),
      '5 km',
    );
  });

  test("the reader's system names the unit the stop is already in", () {
    expect(
      formatDistanceTick(
        const DistanceTick(value: 2, meters: 3218.688, fractionDigits: 0),
        imperial,
      ),
      '2 mi',
    );
  });

  test("the reader's language writes the number and the unit", () {
    const tick = DistanceTick(value: 1.5, meters: 1500, fractionDigits: 1);
    expect(
      formatDistanceTick(tick, const UnitPreferences(language: 'fr-FR')),
      '1,5 km',
    );
    expect(
      formatDistanceTick(tick, const UnitPreferences(language: 'de')),
      '1,5 km',
    );
    expect(
      formatDistanceTick(tick, const UnitPreferences(language: 'zh')),
      '1.5公里',
    );
  });
}
