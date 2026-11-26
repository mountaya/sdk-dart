import 'package:mountaya_geo/src/navigation/rules/way_name.dart';
import 'package:test/test.dart';

/// CONTRACT-GAPS, `geo.navigation.steps`: the `-` the API writes for an unnamed
/// way is told apart by what is written, so a dash spelled with another
/// character, or with a mark on it, is a name, as the native SDKs tell it apart
/// by its scalars.
void main() {
  test('a dash spelled with another character is a name', () {
    for (final name in [
      '\u2010', // hyphen
      '\u2011', // non-breaking hyphen
      '\u2013', // en dash
      '\u2212', // minus sign
      '\ufe63', // small hyphen-minus
      '\uff0d', // fullwidth hyphen-minus
      '\u00ad', // soft hyphen
    ]) {
      expect(wayName(name), name, reason: name.runes.toString());
    }
  });

  test('the dash with a mark on it is a name', () {
    expect(wayName('-\u0301'), '-\u0301');
  });

  test('the dash alone and the empty name are no name', () {
    expect(wayName('-'), isNull);
    expect(wayName(''), isNull);
    expect(wayName(null), isNull);
  });
}
