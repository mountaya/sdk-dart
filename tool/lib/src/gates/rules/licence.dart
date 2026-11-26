import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../contracts/gate_report.dart';

/// The licence of the examples under `examples/`, relative to the root here and in
/// `sdk-typescript` alike: MIT, so a developer copies an example freely.
const String examplesLicence = 'examples/LICENSE';

/// Every copy of the licence the repository ships, relative to its root, with the name of the
/// `sdk-typescript` file it is held to: the root's two texts, each published package's English
/// text as `LICENSE`, the one name pub reads, beside its French text (SPEC.md section 10), and the
/// examples' MIT licence, [examplesLicence].
Map<String, String> licenceCopies(Workspace workspace) => {
  'LICENSE.txt': 'LICENSE.txt',
  'LICENCE.fr.txt': 'LICENCE.fr.txt',
  for (final member in workspace.packages) ...{
    '${member.relativePath}/LICENSE': 'LICENSE.txt',
    '${member.relativePath}/LICENCE.fr.txt': 'LICENCE.fr.txt',
  },
  examplesLicence: examplesLicence,
};

/// Holds every copy of the licence to the bytes `sdk-typescript` ships, the Mountaya SDK License
/// 1.0, where that checkout is beside this one ([typescript]); passes with a note where it is not,
/// which the release refuses instead.
GateReport checkLicence(Workspace workspace, {required String typescript}) {
  final findings = <Finding>[];
  final notes = <String>[];
  final copies = licenceCopies(workspace);
  final present = Directory(typescript).existsSync();
  if (!present) {
    notes.add(
      '${p.normalize(typescript)} is not checked out, so each copy is checked for presence '
      'alone; the release refuses until it is',
    );
  }
  for (final entry in copies.entries) {
    final copy = File(p.join(workspace.root, entry.key));
    if (!copy.existsSync()) {
      findings.add(
        Finding(
          entry.key,
          'the licence is missing: copy sdk-typescript\'s ${entry.value} here',
        ),
      );
      continue;
    }
    if (!present) continue;
    final source = File(p.join(typescript, entry.value));
    if (!source.existsSync()) {
      findings.add(
        Finding(
          entry.key,
          'sdk-typescript holds no ${entry.value} to hold it to',
        ),
      );
      continue;
    }
    if (!const ListEquality<int>().equals(
      copy.readAsBytesSync(),
      source.readAsBytesSync(),
    )) {
      findings.add(
        Finding(
          entry.key,
          'differs from sdk-typescript\'s ${entry.value}: the licence is the TypeScript packages\' '
          'text, byte for byte, never edited for house style',
        ),
      );
    }
  }
  return GateReport(
    gate: 'lint:licence',
    checked:
        '${copies.length} copies of the licence${present ? ', held to sdk-typescript\'s bytes' : ''}',
    findings: findings,
    notes: notes,
  );
}
