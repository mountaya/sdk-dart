import 'dart:convert';

import 'package:mountaya_tool/src/gates/contracts/app_size.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/rules/size_baseline.dart';
import 'package:test/test.dart';

/// The placeholders the measured build compiles in.
const Map<String, String> _measured = {
  'MOUNTAYA_PUBLISHABLE_KEY': 'pk_size_gate',
};

/// A build of scenario 1 whose geo share is 600,000 bytes, which [sizeTolerance] lets grow by
/// 16,384.
AppSize _size({
  String flutter = '3.50.1',
  int scenario = 1,
  int geo = 600000,
  int maplibre = 200000,
  int timezone = 0,
  Map<String, BroughtShare>? brought,
}) => AppSize(
  flutter: flutter,
  scenario: scenario,
  snapshot: 9000000,
  packages: {
    'mountaya_admin': 0,
    'mountaya_client': 400000,
    'mountaya_elements_flutter': 300000,
    'mountaya_geo': geo,
    'mountaya_navigation_flutter': 100000,
  },
  brought:
      brought ??
      {
        'intl': (version: '0.20.3', bytes: 10000),
        'maplibre_gl': (version: '0.28.0', bytes: maplibre),
        'timezone': (version: '0.11.2', bytes: timezone),
      },
);

String _baseline(AppSize size, [SizePlatform platform = SizePlatform.ios]) =>
    printSizeBaseline(platform, size, command: platform.commandWith(_measured));

List<String> _findings(({List<Finding> findings, List<String> notes}) result) =>
    [for (final finding in result.findings) '$finding'];

void main() {
  test(
    'the tolerance is 2% of the baseline or 16 KiB, whichever is larger',
    () {
      expect(sizeTolerance(0), 16384);
      expect(sizeTolerance(100000), 16384);
      expect(sizeTolerance(819200), 16384);
      expect(sizeTolerance(1400000), 28000);
    },
  );

  test('a baseline reads back what it records, beside its build, its '
      'scenario and each brought package\'s version', () {
    final size = _size();
    final text = _baseline(size, SizePlatform.android);
    expect(readSizeBaseline(SizePlatform.android, text), size);
    expect(
      jsonDecode(text),
      allOf(
        containsPair('platform', 'android'),
        containsPair('scenario', 1),
        containsPair(
          'build',
          'flutter build apk --release --target-platform android-arm64 --analyze-size '
              '--dart-define=MOUNTAYA_PUBLISHABLE_KEY=pk_size_gate',
        ),
        containsPair('flutter', '3.50.1'),
        containsPair(
          'brought',
          containsPair('intl', {'version': '0.20.3', 'bytes': 10000}),
        ),
      ),
    );
    expect(text, endsWith('}\n'));
    expect(recordedScenario(SizePlatform.android, text), 1);
  });

  test('refuses a baseline of another platform or of another shape', () {
    expect(
      () => readSizeBaseline(SizePlatform.android, _baseline(_size())),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'it records ios, not android',
        ),
      ),
    );
    expect(
      () => readSizeBaseline(SizePlatform.ios, '{"platform": "ios"}'),
      throwsFormatException,
    );
    expect(
      () => readSizeBaseline(SizePlatform.ios, 'no JSON'),
      throwsFormatException,
    );
    final negative = _baseline(_size())
        .replaceFirst('"mountaya_geo": 600000', '"mountaya_geo": -1');
    expect(
      () => readSizeBaseline(SizePlatform.ios, negative),
      throwsFormatException,
    );
    final unversioned = _baseline(_size())
        .replaceFirst(RegExp(r'"intl": \{[^}]*\}'), '"intl": 10000');
    expect(
      () => readSizeBaseline(SizePlatform.ios, unversioned),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          '`intl` holds no version and count of bytes',
        ),
      ),
    );
  });

  test('each share is held to its own figure: one within the tolerance '
      'passes, one grown past it fails', () {
    final baseline = _baseline(_size());
    final within = compareAppSize(
      SizePlatform.ios,
      _size(geo: 610000),
      baseline,
    );
    expect(within.findings, isEmpty);
    expect(
      within.notes,
      containsAll([
        'ios: mountaya_geo: 595.7 KiB, +9.8 KiB (+1.7%), within tolerance',
        'ios: mountaya_admin: 0 B, +0 B, within tolerance',
        'ios: intl: 9.8 KiB, +0 B (+0.0%), within tolerance',
      ]),
    );
    expect(within.notes.sublist(within.notes.length - 2), [
      'ios: the SDK\'s packages together: 1.34 MiB, +9.8 KiB (+0.7%), reported and not '
          'compared',
      'ios: the whole snapshot: 8.58 MiB, +0 B (+0.0%), never compared',
    ]);

    // The SDK's packages together grow 1.3%, which a summed share's tolerance would let pass.
    final grown = compareAppSize(
      SizePlatform.ios,
      _size(geo: 620000),
      baseline,
    );
    expect(_findings(grown), [
      allOf(
        startsWith(
          'tool/size/ios.json: mountaya_geo: 605.5 KiB, +19.5 KiB (+3.3%), past tolerance '
          '(16.0 KiB)',
        ),
        endsWith('run MOUNTAYA_SIZE_BASELINE=write mise run size:check'),
      ),
    ]);
  });

  test(
    'data an app never reads fails the share of the package carrying it',
    () {
      final result = compareAppSize(
        SizePlatform.ios,
        _size(timezone: 450000),
        _baseline(_size()),
      );
      expect(_findings(result), [
        startsWith(
          'tool/size/ios.json: timezone: 439.5 KiB, +439.5 KiB, past tolerance (16.0 KiB)',
        ),
      ]);
    },
  );

  test('a share that shrinks past the tolerance is a note, not a failure', () {
    final result = compareAppSize(
      SizePlatform.ios,
      _size(maplibre: 150000),
      _baseline(_size()),
    );
    expect(result.findings, isEmpty);
    expect(
      result.notes,
      contains(
        'ios: maplibre_gl: 146.5 KiB, -48.8 KiB (-25.0%), past tolerance (16.0 KiB) as it '
        'shrank: MOUNTAYA_SIZE_BASELINE=write mise run size:check records the smaller figure',
      ),
    );
  });

  test('a package the SDK newly brings fails until it is recorded; one whose '
      'version moved is reported, and one no longer brought is told', () {
    final now = _size(
      brought: {
        'http': (version: '1.6.0', bytes: 30000),
        'intl': (version: '0.20.4', bytes: 90000),
        'maplibre_gl': (version: '0.28.0', bytes: 200000),
      },
    );
    final result = compareAppSize(SizePlatform.ios, now, _baseline(_size()));
    expect(_findings(result), [
      startsWith(
        'tool/size/ios.json: http 1.6.0: 29.3 KiB, a package the SDK now brings that the '
        'baseline does not record',
      ),
    ]);
    expect(
      result.notes,
      containsAll([
        startsWith(
          'ios: intl: 87.9 KiB at 0.20.4, the baseline 9.8 KiB at 0.20.3, so it is reported and '
          'not compared',
        ),
        startsWith('ios: timezone is no longer brought'),
      ]),
    );
  });

  test('a baseline of another scenario, or of none, is reported and not '
      'compared', () {
    final before = jsonEncode({
      'platform': 'ios',
      'build': 'flutter build ios --release --no-codesign --analyze-size',
      'flutter': '3.50.1',
      'snapshot': 3575248,
      'packages': {'mountaya_client': 30741},
      'brought': {'intl': 0},
    });
    final none = compareAppSize(
      SizePlatform.ios,
      _size(timezone: 450000),
      before,
    );
    expect(none.findings, isEmpty);
    expect(
      none.notes.first,
      startsWith(
        'ios: built to scenario 1 of sdk/trail.yaml and the baseline to none, measured before '
        'the gate built Trail, so the figures are reported and not compared',
      ),
    );
    expect(none.notes, contains('ios: timezone 0.11.2: 439.5 KiB'));

    final other = compareAppSize(
      SizePlatform.ios,
      _size(scenario: 2, timezone: 450000),
      _baseline(_size()),
    );
    expect(other.findings, isEmpty);
    expect(
      other.notes.first,
      startsWith(
        'ios: built to scenario 2 of sdk/trail.yaml and the baseline to scenario 1',
      ),
    );
  });

  test(
    'a baseline measured with another Flutter is reported, not compared',
    () {
      final result = compareAppSize(
        SizePlatform.android,
        _size(flutter: '3.51.0', timezone: 450000),
        _baseline(_size(), SizePlatform.android),
      );
      expect(result.findings, isEmpty);
      expect(
        result.notes.first,
        startsWith(
          'android: built with Flutter 3.51.0 and the baseline with 3.50.1, so the figures are '
          'reported and not compared',
        ),
      );
      expect(
        result.notes,
        contains(
          'android: timezone 0.11.2: 439.5 KiB, the baseline 0 B at 0.11.2',
        ),
      );
    },
  );

  test('no baseline fails and says how to record one', () {
    final result = compareAppSize(SizePlatform.android, _size(), null);
    expect(_findings(result), [
      'tool/size/android.json: no baseline: run MOUNTAYA_SIZE_BASELINE=write mise run size:check',
    ]);
    expect(result.notes, [
      'android: mountaya_admin: 0 B',
      'android: mountaya_client: 390.6 KiB',
      'android: mountaya_elements_flutter: 293.0 KiB',
      'android: mountaya_geo: 585.9 KiB',
      'android: mountaya_navigation_flutter: 97.7 KiB',
      'android: intl 0.20.3: 9.8 KiB',
      'android: maplibre_gl 0.28.0: 195.3 KiB',
      'android: timezone 0.11.2: 0 B',
      'android: the SDK\'s packages together: 1.34 MiB, reported and not compared',
      'android: the whole snapshot: 8.58 MiB, never compared',
    ]);

    final unreadable = compareAppSize(SizePlatform.android, _size(), '[]');
    expect(_findings(unreadable), [
      allOf(
        contains('is no size baseline, since it is no JSON object'),
        endsWith('run MOUNTAYA_SIZE_BASELINE=write mise run size:check'),
      ),
    ]);
  });

  test('a baseline that records no share of a published package fails', () {
    final text = _baseline(_size())
        .replaceFirst(RegExp(r'\n    "mountaya_admin": 0,'), '');
    final result = compareAppSize(SizePlatform.ios, _size(), text);
    expect(_findings(result), [
      'tool/size/ios.json: records no share of mountaya_admin, which the workspace publishes: '
          'run MOUNTAYA_SIZE_BASELINE=write mise run size:check',
    ]);
  });

  test('sizes read as a person reads them', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(16384), '16.0 KiB');
    expect(formatBytes(1400000), '1.34 MiB');
  });
}
