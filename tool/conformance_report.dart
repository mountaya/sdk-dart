/// The conformance report of SPEC.md section 9: every package's conformance runners, run on the
/// VM for the pure packages and under Flutter's host runner for the Flutter ones, merged into
/// one `pass`, `fail` or `scoped` per capability.
///
///     dart run tool/conformance_report.dart [--write | --check]
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:mountaya_tool/src/gates/engines/contract_reader.dart';
import 'package:mountaya_tool/src/printer/model/model_digest.dart';
import 'package:mountaya_tool/src/report/rules/conformance_report.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag(
      'write',
      negatable: false,
      help: 'Write sdk/reports/dart.json into the contract checkout (mise run conformance:report).',
    )
    ..addFlag(
      'check',
      negatable: false,
      help: 'Compare the run with the report already written, and fail where they differ.',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Print this usage.');
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln('${error.message}\n\n${parser.usage}');
    exitCode = 64;
    return;
  }
  if (options.flag('help')) {
    stdout
      ..writeln(
        'Runs every package\'s conformance runners, dart test on the VM for a pure package and\n'
        'flutter test on the host for a Flutter one, and merges them into one report: a capability\n'
        'passes only where every case of every run that holds it passed, the studio layer and\n'
        'transport.browser.secret-key are scoped, and every other capability fails. Beside them\n'
        'it lists, under `published`, the names of each capability\'s `dart` column the API\n'
        'baselines under tool/api/ declare, and under `modelDigest` the digest of the model and\n'
        'the elements\' tables it ran against. A plain run prints the report and writes nothing\n'
        'into another repository.\n\n'
        'MOUNTAYA_CONFORMANCE_REPORT=check compares instead of writing, as --check does.\n',
      )
      ..writeln('  dart run tool/conformance_report.dart [--write | --check]\n')
      ..writeln(parser.usage);
    return;
  }
  final mode = Platform.environment['MOUNTAYA_CONFORMANCE_REPORT'];
  final check = options.flag('check') || mode == 'check';
  final write = !check && options.flag('write');

  final root = locateWorkspaceRoot();
  if (root == null) {
    stderr.writeln(
      'No pubspec.yaml declaring workspace: at or above ${Directory.current.path}.',
    );
    exitCode = 1;
    return;
  }
  final workspace = readWorkspace(root);
  final contract = ContractReader.locate();
  final checkout = contract.checkout;
  final registry = contract.registry;
  final capabilities = contract.capabilities;
  if (checkout == null || registry == null || capabilities == null) {
    stderr.writeln(
      'The schemas checkout is absent: set MOUNTAYA_SCHEMAS_DIR or check it out beside.',
    );
    exitCode = 1;
    return;
  }

  // The report names the files on disk, and its ticks were earned by a surface printed from files
  // of its own: no report is written, or compared, where the two are not one (SPEC.md section 9).
  final digest = modelDigest(checkout.directory.path);
  final printed = printedModelDigest(workspace.root);
  if ((write || check) && printed != digest) {
    stderr.writeln(
      'The surface under test was printed from files whose modelDigest is '
      '${printed ?? 'unknown'}, and the contract checkout\'s files are $digest. Run '
      '`mise run generate`, then the conformance again.',
    );
    exitCode = 1;
    return;
  }

  final runs = <Map<String, List<bool>>>[];
  for (final member in workspace.packages) {
    if (!Directory(member.resolve(p.join('test', 'conformance')))
        .existsSync()) {
      continue;
    }
    runs.add(await _run(member, checkout.directory.path));
  }
  final published = publishedNames(
    contract.published ?? const {},
    readDeclaredApi([
      for (final member in workspace.packages)
        if (File(p.join(workspace.root, 'tool', 'api', '${member.name}.txt'))
            case final file when file.existsSync())
          file.readAsStringSync(),
    ]),
  );
  final report = conformanceReport(
    capabilities: capabilities,
    registryVersion: registry.version,
    modelDigest: digest,
    results: mergeResults(runs),
    published: published,
  );
  final statuses = report['capabilities'] as Map<String, String>;
  final counts = <String, int>{};
  for (final status in statuses.values) {
    counts[status] = (counts[status] ?? 0) + 1;
  }
  final columns = contract.published ?? const {};
  final listed = columns.values.fold<int>(
    0,
    (sum, names) => sum + names.length,
  );
  final declared = published.values.fold<int>(
    0,
    (sum, names) => sum + names.length,
  );
  stdout
    ..writeln(
      '\nconformance: ${statuses.length} capabilities at registry version ${registry.version}, '
      'model digest ${report['modelDigest']}: '
      '${counts['pass'] ?? 0} pass, ${counts['fail'] ?? 0} fail, ${counts['scoped'] ?? 0} scoped',
    )
    ..writeln(
      'published: ${columns.length} capabilities name $listed in their `dart` column, '
      '$declared of them declared by tool/api/',
    );

  final target = File(p.join(checkout.sdk, 'reports', 'dart.json'));
  if (check) {
    Map<String, Object?>? written;
    if (target.existsSync()) {
      written = jsonDecode(target.readAsStringSync()) as Map<String, Object?>;
    }
    final differences = reportDifferences(written, report);
    if (differences.isEmpty) {
      stdout.writeln('✓ ${target.path} agrees with this run.');
    } else {
      stdout.writeln('✗ ${target.path} differs from this run:');
      for (final difference in differences) {
        stdout.writeln('  $difference');
      }
      exitCode = 1;
    }
  } else if (write) {
    target
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(reportText(report));
    stdout.writeln('✓ wrote ${target.path}.');
  } else {
    for (final entry in statuses.entries) {
      if (entry.value == 'fail') stdout.writeln('  fail ${entry.key}');
    }
    stdout.writeln(
      '· nothing written: --write writes the report into the contract checkout.',
    );
  }
}

/// Runs [member]'s conformance runners with the runner it needs, the checkout at
/// [schemasDirectory] required, and reads their results.
Future<Map<String, List<bool>>> _run(
  WorkspaceMember member,
  String schemasDirectory,
) async {
  final arguments = member.usesFlutter
      ? const ['test', '--machine', 'test/conformance']
      : const ['test', '--reporter', 'json', 'test/conformance'];
  final executable = member.usesFlutter ? 'flutter' : 'dart';
  stdout.writeln('▸ ${member.name}: $executable ${arguments.join(' ')}');
  final result = await Process.run(
    executable,
    arguments,
    workingDirectory: member.directory,
    environment: {
      'MOUNTAYA_REQUIRE_SCHEMAS': '1',
      'MOUNTAYA_SCHEMAS_DIR': schemasDirectory,
    },
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  final results = caseResults('${result.stdout}');
  final cases = results.values.fold<int>(0, (sum, list) => sum + list.length);
  final passed = results.values.fold<int>(
    0,
    (sum, list) => sum + list.where((passed) => passed).length,
  );
  stdout.writeln(
    '  ${results.length} capabilities, $passed of $cases cases passed',
  );
  return results;
}

/// The `modelDigest` the client's printed surface under the workspace's [root] names, as
/// `schema_version.dart` prints it, or `null` where it names none.
String? printedModelDigest(String root) {
  final printed = File(
    p.join(
      root,
      'packages',
      'mountaya_client',
      'lib',
      'src',
      'generated',
      'schema_version.dart',
    ),
  );
  if (!printed.existsSync()) return null;
  return RegExp(r"modelDigest =\s*'([0-9a-f]{64})'")
      .firstMatch(printed.readAsStringSync())?[1];
}
