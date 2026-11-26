import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.segment-table-cells` states a duration in English alone; these
/// hold the French one `CONTRACT-GAPS.md` answers as the native SDKs do: CLDR
/// 48's narrow units through Geo's own table, alike on every host.
void main() {
  const french = UnitPreferences(language: 'fr');

  test('French writes a duration in CLDR\'s narrow hour and minute', () {
    expect(formatDuration(9320, french), '2h 35min');
  });

  test('French writes whole hours alone, and minutes alone under an hour', () {
    expect(formatDuration(7200, french), '2h');
    expect(formatDuration(1500, french), '25min');
  });

  test('a regional French tag writes as French', () {
    expect(
      formatDuration(9320, const UnitPreferences(language: 'fr-CH')),
      '2h 35min',
    );
  });
}
