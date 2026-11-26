import 'dart:io';

import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/src/printer/model/model_digest.dart';
import 'package:test/test.dart';

/// `modelDigest` as `sdk/SPEC.md` section 11 defines it: SHA-256 over each input's path, a line
/// feed, its length in bytes, a line feed and its bytes, in the contract's fixed order.
void main() {
  // The inputs, an empty file and a byte that is no ASCII among them, digested by an
  // implementation of the definition outside this repository, Python's `hashlib`.
  final inputs = <String, List<int>>{
    'sdk/model.json': '{}\n'.codeUnits,
    'sdk/elements/words.json': '{"a":1}'.codeUnits,
    'sdk/elements/tokens.json': const [],
    'sdk/elements/glyphs.json': const [0xc3, 0xa9],
    'sdk/elements/NOTICE': 'ISC\nMIT\n'.codeUnits,
  };

  test(
    'frames each input by its path and its length in bytes, in the fixed order',
    () {
      expect(
        modelDigestOf(inputs),
        'ab107617a35430cc8795efa66f9ae4a19811acb7b8bb95e3b7863de1aba98b83',
      );
      // The order is the definition's, never the map's.
      expect(
        modelDigestOf(Map.fromEntries(inputs.entries.toList().reversed)),
        modelDigestOf(inputs),
      );
    },
  );

  test('moves with a byte of any input', () {
    final moved = {...inputs, 'sdk/elements/NOTICE': 'ISC\nMIT'.codeUnits};
    expect(modelDigestOf(moved), isNot(modelDigestOf(inputs)));
  });

  test('refuses inputs that leave one out', () {
    expect(
      () => modelDigestOf({...inputs}..remove('sdk/elements/glyphs.json')),
      throwsStateError,
    );
  });

  test('reads the checkout, and is what the printed surface declares', () {
    final checkout = ContractCheckout.locate();
    if (checkout == null) {
      if (ContractCheckout.isRequired) fail('the schemas checkout is absent');
      markTestSkipped('the schemas checkout is absent');
      return;
    }
    final digest = modelDigest(checkout.directory.path);
    expect(digest, matches(RegExp(r'^[0-9a-f]{64}$')));
    final root = ContractCheckout.repositoryRoot()?.path;
    final printed = File(
      '$root/packages/mountaya_client/lib/src/generated/schema_version.dart',
    ).readAsStringSync();
    expect(printed, contains("modelDigest =\n    '$digest';"));
    expect(printed, contains('// $digest.'), reason: 'the header names it');
  });
}
