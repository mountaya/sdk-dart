import 'package:mountaya_geo/src/profile/rules/read_number.dart';
import 'package:test/test.dart';

/// `geo.profile.waypoint-property-value` reads a field's value as ECMAScript's
/// `Number(string)` reads it; the fixture proves a few spellings, and these
/// cases hold the rest of the grammar the native SDKs read.
void main() {
  test('a decimal literal is its value, a bare point read as ECMAScript', () {
    expect(readNumber('1234.56789'), 1234.56789);
    expect(readNumber('.5'), 0.5);
    expect(readNumber('5.'), 5);
    expect(readNumber('-.5e3'), -500);
    expect(readNumber('+2E-2'), 0.02);
  });

  test('the white space at its ends is left out, and none is zero', () {
    expect(readNumber('  42\n'), 42);
    expect(readNumber(''), 0);
    expect(readNumber('   '), 0);
  });

  test('an infinity is spelled as ECMAScript spells it', () {
    expect(readNumber('Infinity'), double.infinity);
    expect(readNumber('-Infinity'), double.negativeInfinity);
    expect(readNumber('inf').isNaN, isTrue);
  });

  test('a prefixed whole number reads in its base, unsigned alone', () {
    expect(readNumber('0x1F'), 31);
    expect(readNumber('0o17'), 15);
    expect(readNumber('0b101'), 5);
    expect(readNumber('-0x1F').isNaN, isTrue);
    expect(readNumber('0x1p3').isNaN, isTrue);
  });

  test('anything else is no number', () {
    for (final text in ['1_000', 'nan', 'abc', '1e', '.', '1.2.3', '٣']) {
      expect(readNumber(text).isNaN, isTrue, reason: text);
    }
  });

  // `CONTRACT-GAPS.md` answers the grammar as `Number(string)` reads it, so a
  // form a platform's own parser reads, as Dart's `double.parse` reads `NaN`
  // and trims U+0085, is no number here, as the JVM's are none in `sdk-kotlin`.
  test('a form only the platform\'s parser reads is no number', () {
    for (final text in ['NaN', '-NaN', '1d', '1f', '42\u0085', '\u008542']) {
      expect(readNumber(text).isNaN, isTrue, reason: text);
    }
  });
}
