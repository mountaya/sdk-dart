import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a language the unit table groups from 10,000 writes no separator '
      'under it', () {
    expect(
      formatElevation(1531, const UnitPreferences(language: 'es')),
      '1531 m',
    );
    expect(
      formatElevation(15310, const UnitPreferences(language: 'es')),
      '15.310 m',
    );
  });

  test('a language outside the table keeps its own minimum grouping '
      'digits', () {
    // Polish writes English patterns, its number grouped as CLDR groups it.
    expect(
      formatElevation(1531, const UnitPreferences(language: 'pl')),
      '1531 m',
    );
    expect(
      formatElevation(15310, const UnitPreferences(language: 'pl')),
      '15\u00a0310 m',
    );
  });

  // CONTRACT-GAPS, `geo.profile.unit-formatting`: no case states a
  // four-digit Italian figure.
  test('Italian, as Spanish, writes no separator under 10,000', () {
    expect(
      formatElevation(1531, const UnitPreferences(language: 'it')),
      '1531 m',
    );
    expect(
      formatElevation(15310, const UnitPreferences(language: 'it')),
      '15.310 m',
    );
  });

  test('a language that groups from 1,000 groups from 1,000', () {
    expect(
      formatElevation(1531, const UnitPreferences(language: 'en-US')),
      '1,531 m',
    );
  });
}
