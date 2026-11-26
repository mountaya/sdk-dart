import 'dart:convert';
import 'dart:math';

import '../contracts/app_size.dart';
import '../contracts/gate_report.dart';

/// The command that records a platform's baseline, which every message of the gate names.
const String recordSizeBaseline =
    'MOUNTAYA_SIZE_BASELINE=write mise run size:check';

/// The growth a share may take on [baseline] bytes before the gate fails: 2% of it or 16 KiB,
/// whichever is larger (SPEC.md section 7).
///
/// A build made twice with one Flutter prints one snapshot, so the tolerance absorbs no noise. It
/// absorbs the ordinary growth of a change that adds code the app calls, so a change does not
/// record a baseline each time, while what the gate exists for is larger: a tree-shake defeated
/// keeps the printed surface the app never calls, and a data table an app never reads, such as
/// the time-zone data `formatDateTime` loads, weighs hundreds of KiB. The floor holds a share that
/// is small or 0 at its baseline, where 2% of it is a few bytes.
int sizeTolerance(int baseline) => max((baseline * 2 / 100).round(), 16 * 1024);

/// The baseline of [platform] holding [size], as `tool/size/<platform>.json` keeps it: the
/// scenario, the build that measured it, [command], the Flutter version, the whole snapshot, each
/// package the workspace publishes and each package the SDK brings with its version.
String printSizeBaseline(
  SizePlatform platform,
  AppSize size, {
  required String command,
}) {
  final document = {
    'platform': platform.name,
    'scenario': size.scenario,
    'build': command,
    'flutter': size.flutter,
    'snapshot': size.snapshot,
    'packages': size.packages,
    'brought': {
      for (final MapEntry(:key, :value) in size.brought.entries)
        key: {'version': value.version, 'bytes': value.bytes},
    },
  };
  return '${const JsonEncoder.withIndent('  ').convert(document)}\n';
}

/// The scenario the baseline [text] of [platform] records, `sdk/trail.yaml`'s version when it was
/// measured, or `null` where it records none, as a baseline measured before the gate built Trail.
///
/// Throws a [FormatException] where [text] is no JSON object, records another platform, or
/// records a scenario that is no whole number.
int? recordedScenario(SizePlatform platform, String text) {
  final Object? document;
  try {
    document = jsonDecode(text);
  } on FormatException catch (error) {
    throw FormatException('it is no JSON: ${error.message}');
  }
  if (document is! Map<String, Object?>) {
    throw const FormatException('it is no JSON object');
  }
  if (document['platform'] case final String recorded
      when recorded != platform.name) {
    throw FormatException('it records $recorded, not ${platform.name}');
  }
  return switch (document['scenario']) {
    null => null,
    final int scenario => scenario,
    _ => throw const FormatException('its scenario is no whole number'),
  };
}

/// Reads the baseline of [platform] that [printSizeBaseline] wrote.
///
/// Throws a [FormatException] where [text] is no such baseline.
AppSize readSizeBaseline(SizePlatform platform, String text) {
  final Object? document;
  try {
    document = jsonDecode(text);
  } on FormatException catch (error) {
    throw FormatException('it is no JSON: ${error.message}');
  }
  if (document case {
    'platform': final String recorded,
    'scenario': final int scenario,
    'flutter': final String flutter,
    'snapshot': final int snapshot,
    'packages': final Map<String, Object?> packages,
    'brought': final Map<String, Object?> brought,
  }) {
    if (recorded != platform.name) {
      throw FormatException('it records $recorded, not ${platform.name}');
    }
    return AppSize(
      flutter: flutter,
      scenario: scenario,
      snapshot: snapshot,
      packages: {
        for (final MapEntry(:key, :value) in packages.entries)
          key: _bytes(key, value),
      },
      brought: {
        for (final MapEntry(:key, :value) in brought.entries)
          key: switch (value) {
            {'version': final String version, 'bytes': final Object? bytes} => (
              version: version,
              bytes: _bytes(key, bytes),
            ),
            _ => throw FormatException(
              '`$key` holds no version and count of bytes',
            ),
          },
      },
    );
  }
  throw const FormatException(
    'it holds no platform, scenario, flutter, snapshot, packages and brought',
  );
}

/// Holds [measured], the build of [platform], to its baseline, [baseline] being the text of
/// `tool/size/<platform>.json` or `null` where there is none (SPEC.md section 7).
///
/// Each package the workspace publishes and each package the SDK brings is a share of its own,
/// held to its own figure. A share that grows past [sizeTolerance] is a finding; one that shrinks
/// past it is a note, since a smaller app is no defect and recording it is the person's choice; a
/// package the SDK brings that the baseline does not record is a finding until it is recorded,
/// and one whose version moved is reported and not compared. The SDK's packages together are
/// reported, and the whole snapshot is never compared. A baseline measured to another scenario of
/// `sdk/trail.yaml`, or to none, or with another Flutter, is reported and not compared, since the
/// app or the compiler moved under every figure.
({List<Finding> findings, List<String> notes}) compareAppSize(
  SizePlatform platform,
  AppSize measured,
  String? baseline,
) {
  final findings = <Finding>[];
  final notes = <String>[];
  final path = platform.baselinePath;
  final prefix = platform.name;

  if (baseline == null) {
    findings.add(Finding(path, 'no baseline: run $recordSizeBaseline'));
    notes.addAll(describeShares(platform, measured));
    return (findings: findings, notes: notes);
  }
  final int? scenario;
  final AppSize recorded;
  try {
    scenario = recordedScenario(platform, baseline);
    if (scenario != measured.scenario) {
      notes
        ..add(
          '$prefix: built to scenario ${measured.scenario} of sdk/trail.yaml and the baseline '
          '${scenario == null ? 'to none, measured before the gate built Trail' : 'to scenario $scenario'}, '
          'so the figures are reported and not compared: a scenario moves what the app does, and '
          '$recordSizeBaseline records them for this one',
        )
        ..addAll(describeShares(platform, measured));
      return (findings: findings, notes: notes);
    }
    recorded = readSizeBaseline(platform, baseline);
  } on FormatException catch (error) {
    findings.add(
      Finding(
        path,
        'is no size baseline, since ${error.message}: run $recordSizeBaseline',
      ),
    );
    notes.addAll(describeShares(platform, measured));
    return (findings: findings, notes: notes);
  }
  if (recorded.flutter != measured.flutter) {
    notes
      ..add(
        '$prefix: built with Flutter ${measured.flutter} and the baseline with '
        '${recorded.flutter}, so the figures are reported and not compared: a snapshot is the '
        'compiler\'s and the framework\'s as much as the SDK\'s, and $recordSizeBaseline records '
        'them for this Flutter',
      )
      ..addAll(describeShares(platform, measured, baseline: recorded));
    return (findings: findings, notes: notes);
  }

  void hold(String share, int bytes, int was) {
    final tolerance = sizeTolerance(was);
    final change = bytes - was;
    final moved = '$share: ${formatBytes(bytes)}, ${_moved(change, was)}';
    if (change > tolerance) {
      findings.add(
        Finding(
          path,
          '$moved, past tolerance (${formatBytes(tolerance)}): find what defeats tree-shaking or '
          'what data the app now links, and after a deliberate change run $recordSizeBaseline',
        ),
      );
    } else if (-change > tolerance) {
      notes.add(
        '$prefix: $moved, past tolerance (${formatBytes(tolerance)}) as it shrank: '
        '$recordSizeBaseline records the smaller figure',
      );
    } else {
      notes.add('$prefix: $moved, within tolerance');
    }
  }

  for (final MapEntry(key: package, value: bytes)
      in measured.packages.entries) {
    final was = recorded.packages[package];
    if (was == null) {
      findings.add(
        Finding(
          path,
          'records no share of $package, which the workspace publishes: run '
          '$recordSizeBaseline',
        ),
      );
    } else {
      hold(package, bytes, was);
    }
  }
  for (final MapEntry(key: package, value: now) in measured.brought.entries) {
    final was = recorded.brought[package];
    if (was == null) {
      findings.add(
        Finding(
          path,
          '$package ${now.version}: ${formatBytes(now.bytes)}, a package the SDK now brings that '
          'the baseline does not record: find what brings it, and after a deliberate change run '
          '$recordSizeBaseline',
        ),
      );
    } else if (was.version != now.version) {
      notes.add(
        '$prefix: $package: ${formatBytes(now.bytes)} at ${now.version}, the baseline '
        '${formatBytes(was.bytes)} at ${was.version}, so it is reported and not compared: '
        '$recordSizeBaseline records it at this version',
      );
    } else {
      hold(package, now.bytes, was.bytes);
    }
  }
  for (final package in recorded.brought.keys) {
    if (measured.brought.containsKey(package)) continue;
    notes.add(
      '$prefix: $package is no longer brought, where the baseline records '
      '${formatBytes(recorded.brought[package]?.bytes ?? 0)} of it: $recordSizeBaseline drops it',
    );
  }
  notes.addAll(_totals(platform, measured, recorded));
  return (findings: findings, notes: notes);
}

/// One line per share of [size], the build of [platform], with the figure [baseline] records
/// beside it where one is given, then the SDK's packages together and the whole snapshot.
List<String> describeShares(
  SizePlatform platform,
  AppSize size, {
  AppSize? baseline,
}) {
  final lines = <String>[];
  for (final MapEntry(key: package, value: bytes) in size.packages.entries) {
    final was = baseline?.packages[package];
    lines.add(
      '${platform.name}: $package: ${formatBytes(bytes)}'
      '${was == null ? '' : ', the baseline ${formatBytes(was)}'}',
    );
  }
  for (final MapEntry(key: package, value: now) in size.brought.entries) {
    final was = baseline?.brought[package];
    lines.add(
      '${platform.name}: $package ${now.version}: ${formatBytes(now.bytes)}'
      '${was == null ? '' : ', the baseline ${formatBytes(was.bytes)} at ${was.version}'}',
    );
  }
  return [...lines, ..._totals(platform, size, baseline)];
}

/// The SDK's packages together, which are reported, and the whole snapshot, which is never
/// compared, each with its move on [baseline] where one is given.
List<String> _totals(
  SizePlatform platform,
  AppSize size,
  AppSize? baseline,
) => [
  '${platform.name}: the SDK\'s packages together: ${formatBytes(size.sdk)}'
      '${baseline == null ? '' : ', ${_moved(size.sdk - baseline.sdk, baseline.sdk)}'}, reported '
      'and not compared',
  '${platform.name}: the whole snapshot: ${formatBytes(size.snapshot)}'
      '${baseline == null ? '' : ', ${_moved(size.snapshot - baseline.snapshot, baseline.snapshot)}'}, '
      'never compared',
];

/// [bytes] as a person reads them: `512 B`, `12.3 KiB`, `1.18 MiB`.
String formatBytes(int bytes) {
  const kib = 1024;
  const mib = kib * 1024;
  if (bytes.abs() < kib) return '$bytes B';
  if (bytes.abs() < mib) return '${(bytes / kib).toStringAsFixed(1)} KiB';
  return '${(bytes / mib).toStringAsFixed(2)} MiB';
}

/// A move of [change] bytes on [was]: its sign and its bytes, and its share of [was] where [was]
/// is more than nothing.
String _moved(int change, int was) =>
    '${_signed(change)}${was == 0 ? '' : ' (${_signedPercent(change, was)})'}';

String _signed(int change) =>
    change < 0 ? '-${formatBytes(-change)}' : '+${formatBytes(change)}';

String _signedPercent(int change, int baseline) =>
    '${change < 0 ? '' : '+'}${(change / baseline * 100).toStringAsFixed(1)}%';

int _bytes(String name, Object? value) => switch (value) {
  final int bytes when bytes >= 0 => bytes,
  _ => throw FormatException('`$name` holds no count of bytes'),
};
