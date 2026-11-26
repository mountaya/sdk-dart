import 'package:mountaya_client/src/transport/rules/has_url_scheme.dart';
import 'package:test/test.dart';

/// The cases `sdk-kotlin`'s `Url` holds for the same rule, which `sdk-swift` applies too.
void main() {
  test('a scheme, a colon and something after it is a URL', () {
    for (final text in [
      'https://proxy.example.com/mountaya',
      'HTTPS://Data.Mountaya.com/',
      'http://localhost:8080',
      'urn:isbn:0451450523',
      'mountaya+test://x',
      'a.b-c:d',
    ]) {
      expect(hasUrlScheme(text), isTrue, reason: text);
    }
  });

  test('a path, a host and a bare scheme are no URL', () {
    for (final text in [
      '',
      'data.mountaya.com',
      'www.example.com',
      '/v1/itineraries',
      '://x.com',
      'https:',
      '1http://x',
      'ht tp://x',
      'ht_tp://x',
    ]) {
      expect(hasUrlScheme(text), isFalse, reason: text);
    }
  });

  test('a line break anywhere after the scheme is refused', () {
    for (final unit in [0x0a, 0x0d, 0x85, 0x2028, 0x2029]) {
      final lineBreak = String.fromCharCode(unit);
      expect(hasUrlScheme('https://x$lineBreak'), isFalse, reason: '$unit');
      expect(hasUrlScheme('https://a${lineBreak}b'), isFalse, reason: '$unit');
    }
    expect(hasUrlScheme('https://a${String.fromCharCode(0x09)}b'), isTrue);
  });
}
