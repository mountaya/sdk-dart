/// Prints the generated surface from the contract checkout (`MOUNTAYA_SCHEMAS_DIR`, or `schemas`
/// beside this repository): `mountaya_client`'s and `mountaya_admin`'s from `sdk/model.json`, split
/// by the unit it states, with the packages' own version read from `mountaya_client`'s pubspec
/// and the digest of the files it reads, `modelDigest`, and the elements' data from
/// `sdk/elements/` (SPEC.md section 3).
///
///     mise exec -- dart run tool/generate.dart [--check]
///
/// Without `--check` it writes every file whose bytes differ and deletes every file under a
/// generated directory it no longer prints. `--check` writes and deletes nothing, lists every path
/// that differs, and exits non-zero where one does: it is `mise run generate:check`.
library;

import 'dart:io';

import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/src/printer/client/print_client.dart';
import 'package:mountaya_tool/src/printer/elements/elements_table_exception.dart';
import 'package:mountaya_tool/src/printer/elements/notices_printer.dart'
    as elements;
import 'package:mountaya_tool/src/printer/elements/print_elements.dart'
    as elements;
import 'package:mountaya_tool/src/printer/generate/printed_tree.dart';
import 'package:mountaya_tool/src/printer/client/printed_files.dart';
import 'package:mountaya_tool/src/printer/model/model.dart';
import 'package:mountaya_tool/src/printer/model/model_digest.dart';
import 'package:mountaya_tool/src/printer/model/printer_error.dart';
import 'package:mountaya_tool/src/printer/model/unit.dart';
import 'package:path/path.dart' as p;

/// Where the packages sit, from the repository's root: the client's printed files are keyed from
/// there.
const String packagesDirectory = 'packages';

/// Where `mountaya_client` sits, from the repository's root.
const String clientPackage = 'packages/mountaya_client';

void main(List<String> arguments) {
  final check = arguments.contains('--check');
  final unknown = arguments.where((argument) => argument != '--check').toList();
  if (unknown.isNotEmpty) {
    stderr.writeln('usage: dart run tool/generate.dart [--check]');
    exitCode = 64;
    return;
  }
  final root = ContractCheckout.repositoryRoot();
  final checkout = ContractCheckout.locate();
  if (root == null || checkout == null) {
    stderr.writeln(
      'the schemas checkout is absent; set MOUNTAYA_SCHEMAS_DIR or check it out beside this '
      'repository',
    );
    exitCode = 1;
    return;
  }

  final PrintedTree tree;
  try {
    tree = printTree(
      checkout.directory.path,
      packageVersion: clientPackageVersion(root.path),
    );
  } on PrinterError catch (refusal) {
    stderr.writeln(refusal.message);
    exitCode = 1;
    return;
  } on ElementsTableException catch (refusal) {
    stderr.writeln(refusal.message);
    exitCode = 1;
    return;
  }

  if (check) {
    final drifted = tree.drifted(root.path);
    final stale = tree.stale(root.path);
    for (final path in drifted) {
      stderr.writeln('$path differs from what the contract prints');
    }
    for (final path in stale) {
      stderr.writeln('$path is no file the contract prints');
    }
    if (drifted.isNotEmpty || stale.isNotEmpty) {
      stderr.writeln('run: mise exec -- dart run tool/generate.dart');
      exitCode = 1;
      return;
    }
    stdout.writeln('${tree.files.length} printed files match the contract');
    return;
  }
  final result = tree.write(root.path);
  stdout.writeln(
    '${tree.files.length} files printed from the contract: ${result.written} written, '
    '${result.removed} removed',
  );
}

/// The version `mountaya_client`'s pubspec names under the repository's [root], which the release
/// writes into every package's pubspec and the printer prints as `packageVersion`.
String clientPackageVersion(String root) {
  final pubspec = File(p.join(root, clientPackage, 'pubspec.yaml'));
  final version = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync())?[1];
  if (version == null) {
    throw PrinterError('${pubspec.path} names no version');
  }
  return version;
}

/// Everything the contract checkout at [checkout] prints from its `sdk/` directory, and the
/// directories it owns, with [packageVersion] as the version every request names the SDK by and
/// the digest of the files it reads, `modelDigest`, in every printed header of the client.
PrintedTree printTree(String checkout, {required String packageVersion}) {
  final sdk = p.join(checkout, 'sdk');
  final model = Model.parse(File(p.join(sdk, 'model.json')).readAsStringSync());
  final digest = modelDigest(checkout);
  final client = printClient(
    model,
    packageVersion: packageVersion,
    modelDigest: digest,
  );
  return PrintedTree(
    files: {
      for (final MapEntry(key: path, value: text) in client.entries)
        '$packagesDirectory/$path': text,
      ...elements.printElements(p.join(sdk, 'elements'), digest: digest),
    },
    directories: [
      for (final unit in Unit.values)
        '$packagesDirectory/${unit.at('lib/src/generated')}',
      elements.generatedDirectory,
    ],
  );
}
