import 'dart:io';

import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/src/printer/client/print_client.dart';
import 'package:mountaya_tool/src/printer/model/model.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The printer held by golden files (SPEC.md section 3): a miniature model holding one of every
/// kind the printer reads, and both units of the client, prints exactly the files beside it, each
/// under `expected/` at its path from the directory the packages sit in, `mountaya_client/lib/…`
/// or `mountaya_admin/lib/…`, with `.golden` after it, so no analyzer reads them as Dart.
///
/// `MOUNTAYA_GOLDEN=write` rewrites the goldens after a deliberate change, so the diff is the
/// review.
/// The digest the goldens' header names: a miniature model is read from no checkout, so it is
/// a placeholder of the digest's length.
const String goldenDigest =
    '0000000000000000000000000000000000000000000000000000000000000000';

void main() {
  final root = ContractCheckout.repositoryRoot();
  final golden = p.join(root?.path ?? '', 'tool', 'test', 'printer', 'golden');
  final expected = Directory(p.join(golden, 'expected'));

  test('the miniature model prints its goldens', () {
    final model = Model.parse(
      File(p.join(golden, 'model.json')).readAsStringSync(),
    );
    final printed = printClient(
      model,
      packageVersion: '1.2.3',
      modelDigest: goldenDigest,
    );
    if (Platform.environment['MOUNTAYA_GOLDEN'] == 'write') {
      if (expected.existsSync()) expected.deleteSync(recursive: true);
      for (final MapEntry(key: path, value: text) in printed.entries) {
        File(p.join(expected.path, '$path.golden'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(text);
      }
      return;
    }
    final goldens = {
      if (expected.existsSync())
        for (final file in expected.listSync(recursive: true).whereType<File>())
          p.posix.joinAll(p.split(p.relative(file.path, from: expected.path))):
              file,
    };
    for (final MapEntry(key: path, value: text) in printed.entries) {
      final file = goldens['$path.golden'];
      expect(file, isNotNull, reason: '$path is printed and has no golden');
      expect(
        text,
        file?.readAsStringSync(),
        reason: '$path differs from its golden',
      );
    }
    final extra = goldens.keys.where(
      (path) => !printed.containsKey(
        path.substring(0, path.length - '.golden'.length),
      ),
    );
    expect(extra, isEmpty, reason: 'goldens no printed file matches');
  });
}
