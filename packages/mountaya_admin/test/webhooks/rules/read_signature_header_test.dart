import 'package:mountaya_admin/src/webhooks/rules/read_signature_header.dart';
import 'package:test/test.dart';

/// How a `Mountaya-Signature` header is split and trimmed, where `transport.webhooks.verify-signature`
/// states no case, as `CONTRACT-GAPS.md` answers it: the first SDK's reading of the header.
void main() {
  test('trims from each key and value the white space ECMAScript trims', () {
    final header = readSignatureHeader(
      '\u3000t\u00a0=\t1000000\ufeff,\n v1 = abc\u2028',
    );
    expect(header?.stated, '1000000');
    expect(header?.timestamp, 1000000);
    expect(header?.signatures, ['abc']);
    // A zero width space is no white space ECMAScript trims, so the `t` is no whole seconds.
    expect(readSignatureHeader('t=1000000\u200b,v1=abc'), isNull);
  });

  test('reads a t of 9007199254740991, and a larger one is malformed', () {
    expect(
      readSignatureHeader('t=9007199254740991,v1=abc')?.timestamp,
      largestSignedSeconds,
    );
    expect(readSignatureHeader('t=9007199254740992,v1=abc'), isNull);
    expect(readSignatureHeader('t=99999999999999999999,v1=abc'), isNull);
  });

  test('reads an empty v1 as a signature', () {
    expect(readSignatureHeader('t=1,v1=')?.signatures, ['']);
  });

  test('is malformed where an element holds no =, an empty one included', () {
    for (final header in ['t=1,v1=abc,', 't=1,,v1=abc', 't=1,v1=abc,flag']) {
      expect(readSignatureHeader(header), isNull, reason: header);
    }
  });

  test('parts a key from its value at the first =', () {
    expect(readSignatureHeader('t=1,v1=a=b')?.signatures, ['a=b']);
  });

  test('compares a key exactly, so V1 is a key passed over', () {
    expect(readSignatureHeader('t=1,V1=abc'), isNull);
    expect(readSignatureHeader('t=1,V1=abc,v1=def')?.signatures, ['def']);
    expect(readSignatureHeader('T=1,v1=abc'), isNull);
  });
}
