/// The app-size gate of SPEC.md section 7, run as `mise run size:check`: Trail, the sample app,
/// built in release with `--analyze-size` and the contract's `sdk/trail.yaml` placeholders, and
/// what the SDK adds to its Dart AOT snapshot held to the baselines under `tool/size/`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:mountaya_tool/src/conformance/contracts/contract_checkout.dart';
import 'package:mountaya_tool/src/gates/contracts/app_size.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/size_analysis.dart';
import 'package:mountaya_tool/src/gates/rules/size_baseline.dart';
import 'package:mountaya_tool/src/gates/rules/trail_scenario.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Builds Trail, examples/trail, in release with Flutter's size analysis, for Android everywhere
and for iOS on macOS alone, each setting compiled in as the placeholder the contract's
sdk/trail.yaml gives it under `measured`, read from the schemas checkout beside this one or
MOUNTAYA_SCHEMAS_DIR:

  flutter build apk --release --target-platform android-arm64 --analyze-size --dart-define=...
  flutter build ios --release --no-codesign --analyze-size --dart-define=...

then reads the summary Flutter writes under ~/.flutter-devtools/ and holds the Dart AOT
snapshot's bytes to tool/size/<platform>.json, one share per package: each package the workspace
publishes, and each third-party package the SDK brings that Trail does not take itself, read from
`flutter pub deps --json` with the version resolved. A share that grows past 2% of its baseline
or 16 KiB, whichever is larger, fails, and so does a package the SDK newly brings; a brought
package whose version moved, and a baseline measured to another scenario or with another
Flutter, are reported and not compared. The SDK's packages together are reported, and the whole
snapshot never compared. MOUNTAYA_SIZE_BASELINE=write records the figures after a deliberate
change. Flutter's summary is deleted once its platform passes, and kept for DevTools where it
fails.

  dart run tool/size_gate.dart [--platform android|ios]... [--analysis <file>]

--platform builds the platforms it names and no other. --analysis reads a summary a build
already wrote, in place of a build, for the platform its type names.''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) async {
  final parser = ArgParser()
    ..addMultiOption(
      'platform',
      allowed: [for (final platform in SizePlatform.values) platform.name],
    )
    ..addOption('analysis')
    ..addFlag('help', abbr: 'h', negatable: false);
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    return _refused('${error.message}: `dart run tool/size_gate.dart --help`');
  }
  final given = options.option('analysis');
  final named = [
    for (final name in options.multiOption('platform'))
      SizePlatform.values.byName(name),
  ];
  if (given != null && named.isNotEmpty) {
    return _refused(
      '--analysis reads the platform its summary names, so it takes no --platform',
    );
  }
  final flutter = await _flutterVersion();
  if (flutter == null) {
    return _refused(
      '`flutter --version --machine` named no Flutter version: run the gate under mise, '
      '`mise run size:check`, after `mise install`',
    );
  }
  final scenario = _scenario();
  if (scenario.refusal case final refusal?) return _refused(refusal);
  final trail = scenario.trail;
  if (trail == null) return _refused('sdk/trail.yaml read as no scenario');
  final brought = await _brought(workspace);
  if (brought.refusal case final refusal?) return _refused(refusal);
  final bringing = brought.packages ?? const <String, String>{};

  final write = Platform.environment['MOUNTAYA_SIZE_BASELINE'] == 'write';
  final findings = <Finding>[];
  final notes = <String>[];
  final measured = <String>[];

  void hold(
    SizePlatform platform,
    String summary,
    Object? analysis, {
    required bool built,
  }) {
    final AppSize size;
    try {
      size = measureAppSize(
        readSnapshotBytes(analysis),
        sdkPackages: [for (final member in workspace.packages) member.name],
        brought: bringing,
        flutter: flutter,
        scenario: trail.version,
      );
    } on FormatException catch (error) {
      findings.add(
        Finding(platform.baselinePath, '$summary: ${error.message}'),
      );
      return;
    }
    measured.add(platform.name);
    final baseline = File(p.join(workspace.root, platform.baselinePath));
    var passed = true;
    if (write) {
      baseline
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          printSizeBaseline(
            platform,
            size,
            command: platform.commandWith(trail.measured),
          ),
        );
      notes
        ..add(
          'recorded ${platform.baselinePath}, measured with Flutter $flutter',
        )
        ..addAll(describeShares(platform, size));
    } else {
      final result = compareAppSize(
        platform,
        size,
        baseline.existsSync() ? baseline.readAsStringSync() : null,
      );
      findings.addAll(result.findings);
      notes.addAll(result.notes);
      passed = result.findings.isEmpty;
    }
    if (!built) return;
    if (passed) {
      try {
        File(summary).deleteSync();
      } on FileSystemException catch (error) {
        notes.add(
          '${platform.name}: Flutter\'s summary $summary was not deleted: ${error.message}',
        );
      }
    } else {
      notes.add(
        '${platform.name}: Flutter\'s summary is kept at $summary, which '
        '`dart devtools --appSizeBase=$summary` opens',
      );
    }
  }

  if (given != null) {
    final read = _readJson(given);
    if (read.error case final error?) return _refused(error);
    final platform = platformOfAnalysis(read.document);
    if (platform == null) {
      return _refused(
        '$given is no summary of an APK or an iOS app: its type is neither `apk` nor `ios`',
      );
    }
    hold(platform, given, read.document, built: false);
  } else {
    final platforms = named.isNotEmpty
        ? named
        : [SizePlatform.android, if (Platform.isMacOS) SizePlatform.ios];
    if (!Platform.isMacOS && named.isEmpty) {
      notes.add(
        'ios: macOS alone builds the iOS side, so its baseline is not read here',
      );
    }
    for (final platform in platforms) {
      if (platform == SizePlatform.ios && !Platform.isMacOS) {
        findings.add(
          Finding(platform.baselinePath, 'macOS alone builds the iOS side'),
        );
        continue;
      }
      final built = await _build(workspace, platform, trail.measured);
      if (built.failure case final failure?) {
        findings.add(failure);
        continue;
      }
      if (built.summary case final summary?) {
        final read = _readJson(summary);
        if (read.error case final error?) {
          findings.add(Finding(platform.baselinePath, error));
          continue;
        }
        hold(platform, summary, read.document, built: true);
      }
    }
  }

  return GateReport(
    gate: 'size:check',
    checked: measured.isEmpty
        ? 'no release build was measured'
        : '${measured.join(' and ')}: the Dart AOT snapshot of Trail\'s release build, scenario '
              '${trail.version}, read package by package against tool/size/',
    findings: findings,
    notes: notes,
  );
});

GateReport _refused(String message) => GateReport(
  gate: 'size:check',
  checked: 'nothing',
  findings: [Finding('tool/size_gate.dart', message)],
);

/// The JSON document at [path], or the error that says why it reads as none.
({Object? document, String? error}) _readJson(String path) {
  try {
    return (document: jsonDecode(File(path).readAsStringSync()), error: null);
  } on FileSystemException catch (error) {
    return (document: null, error: '$path cannot be read: ${error.message}');
  } on FormatException catch (error) {
    return (document: null, error: '$path reads as no JSON: ${error.message}');
  }
}

/// The Flutter version on the path, `frameworkVersion` as `flutter --version --machine` reports
/// it, or `null` where none answers.
Future<String?> _flutterVersion() async {
  final ProcessResult result;
  try {
    result = await Process.run('flutter', const ['--version', '--machine']);
  } on ProcessException {
    return null;
  }
  if (result.exitCode != 0) return null;
  final output = '${result.stdout}';
  final start = output.indexOf('{');
  final end = output.lastIndexOf('}');
  if (start < 0 || end < start) return null;
  try {
    if (jsonDecode(output.substring(start, end + 1)) case {
      'frameworkVersion': final String version,
    }) {
      return version;
    }
  } on FormatException {
    return null;
  }
  return null;
}

/// The scenario the contract's `sdk/trail.yaml` describes, read from the schemas checkout, or the
/// refusal that says why there is none: the gate builds Trail as the scenario has it built, its
/// settings compiled in as their placeholders, and records the scenario's version.
({TrailScenario? trail, String? refusal}) _scenario() {
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    return (
      trail: null,
      refusal:
          'the schemas checkout is absent, and the gate builds Trail with the placeholders its '
          'sdk/trail.yaml names: set MOUNTAYA_SCHEMAS_DIR or check it out beside',
    );
  }
  final file = File(p.join(checkout.sdk, 'trail.yaml'));
  if (!file.existsSync()) {
    return (trail: null, refusal: '${file.path} is missing');
  }
  try {
    return (trail: readTrailScenario(file.readAsStringSync()), refusal: null);
  } on FormatException catch (error) {
    return (trail: null, refusal: '${file.path} ${error.message}');
  }
}

/// The third-party packages the SDK brings into Trail, each with its version, read from the
/// resolution `flutter pub deps --json` reports there ([broughtBySdk]), or the refusal that says
/// why there is none.
Future<({Map<String, String>? packages, String? refusal})> _brought(
  Workspace workspace,
) async {
  final app = p.join(workspace.root, measuredApp);
  final got = await Process.run('flutter', const [
    'pub',
    'get',
  ], workingDirectory: app);
  if (got.exitCode != 0) {
    return (
      packages: null,
      refusal:
          '`flutter pub get` failed in $measuredApp: ${'${got.stderr}'.trim()}',
    );
  }
  final deps = await Process.run('flutter', const [
    'pub',
    'deps',
    '--json',
  ], workingDirectory: app);
  final output = '${deps.stdout}';
  final start = output.indexOf('{');
  if (deps.exitCode != 0 || start < 0) {
    return (
      packages: null,
      refusal:
          '`flutter pub deps --json` failed in $measuredApp: ${'${deps.stderr}'.trim()}',
    );
  }
  final Object? graph;
  try {
    graph = jsonDecode(output.substring(start));
  } on FormatException catch (error) {
    return (
      packages: null,
      refusal: '`flutter pub deps --json` printed no JSON: ${error.message}',
    );
  }
  if (graph is! Map<String, Object?>) {
    return (
      packages: null,
      refusal: '`flutter pub deps --json` printed no graph',
    );
  }
  return (
    packages: broughtBySdk(
      graph,
      sdkPackages: {for (final member in workspace.packages) member.name},
    ),
    refusal: null,
  );
}

/// Builds Trail for [platform] in release with `--analyze-size`, each setting of [measured]
/// compiled in as its placeholder, its output streamed through, and answers the path of the summary
/// Flutter wrote, or the finding that says why there is none.
///
/// The intermediate files go to the app's `build/size/<platform>/`, written over by each run, where
/// Flutter's default is a new directory per run.
Future<({String? summary, Finding? failure})> _build(
  Workspace workspace,
  SizePlatform platform,
  Map<String, String> measured,
) async {
  final app = p.join(workspace.root, measuredApp);
  final arguments = [
    ...platform.buildWith(measured),
    '--code-size-directory',
    p.join(app, 'build', 'size', platform.name),
  ];
  stdout.writeln(
    '\n▸ size:check ${platform.name}: ${platform.commandWith(measured)}',
  );
  final Process process;
  try {
    process = await Process.start('flutter', arguments, workingDirectory: app);
  } on ProcessException catch (error) {
    return (
      summary: null,
      failure: Finding(
        measuredApp,
        'flutter could not be started: ${error.message}',
      ),
    );
  }
  String? summary;
  final reading = process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .forEach((line) {
        stdout.writeln(line);
        summary ??= analysisPathIn(line);
      });
  final forwarding = stderr.addStream(process.stderr);
  final code = await process.exitCode;
  await reading;
  await forwarding;
  if (code != 0) {
    return (
      summary: null,
      failure: Finding(
        measuredApp,
        'the ${platform.name} release build failed with exit code $code: its output is above',
      ),
    );
  }
  final written = summary;
  if (written == null) {
    return (
      summary: null,
      failure: Finding(
        measuredApp,
        'the ${platform.name} release build named no size analysis: Flutter printed no '
        '"A summary of your ... analysis can be found at" line',
      ),
    );
  }
  return (summary: written, failure: null);
}
