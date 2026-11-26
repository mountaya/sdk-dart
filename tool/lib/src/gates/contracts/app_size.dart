import 'package:collection/collection.dart';

/// The app the size gate builds: Trail, the sample app the contract's `sdk/trail.yaml` describes
/// (SPEC.md section 7), relative to the repository's root.
const String measuredApp = 'examples/trail';

/// A platform the size gate builds Trail for (SPEC.md section 7).
enum SizePlatform {
  /// A release APK for one ABI, arm64, since `--analyze-size` reads one at a time.
  android(
    analysisType: 'apk',
    build: [
      'build',
      'apk',
      '--release',
      '--target-platform',
      'android-arm64',
      '--analyze-size',
    ],
  ),

  /// A release app for iOS devices, unsigned, which only macOS builds.
  ios(
    analysisType: 'ios',
    build: ['build', 'ios', '--release', '--no-codesign', '--analyze-size'],
  );

  const SizePlatform({required this.analysisType, required this.build});

  /// The `type` Flutter's size analysis of this platform's build states.
  final String analysisType;

  /// The arguments `flutter` builds the app with, the defines and the code-size directory left
  /// out.
  final List<String> build;

  /// The arguments `flutter` builds the app with, [measured] compiled in, each setting a
  /// `--dart-define` of its placeholder in the order the scenario lists them.
  List<String> buildWith(Map<String, String> measured) => [
    ...build,
    for (final MapEntry(:key, :value) in measured.entries)
      '--dart-define=$key=$value',
  ];

  /// The build as a person would type it, [measured] compiled in, which the baseline records.
  String commandWith(Map<String, String> measured) =>
      ['flutter', ...buildWith(measured)].join(' ');

  /// The baseline of this platform, relative to the repository's root.
  String get baselinePath => 'tool/size/$name.json';
}

/// A package the SDK brings into an app, as one build holds it: the [version] the app resolved,
/// and the snapshot's [bytes] of it.
typedef BroughtShare = ({String version, int bytes});

/// What the SDK adds to one release build of Trail: bytes of the build's Dart AOT snapshot, as
/// Flutter's size analysis attributes them to each package (SPEC.md section 7).
final class AppSize {
  /// The figures of a build of the scenario [scenario] made with Flutter [flutter].
  AppSize({
    required this.flutter,
    required this.scenario,
    required this.snapshot,
    required Map<String, int> packages,
    required Map<String, BroughtShare> brought,
  }) : packages = _sorted(packages),
       brought = _sorted(brought);

  /// The Flutter version the build was made with, `frameworkVersion` as `flutter --version
  /// --machine` reports it.
  final String flutter;

  /// The version of the scenario the app was built to, `sdk/trail.yaml`'s `version`.
  final int scenario;

  /// Every byte of the Dart AOT snapshot the analysis attributes, the app's own and Flutter's
  /// included.
  final int snapshot;

  /// Each package the workspace publishes, with its bytes, one share each; a package the app does
  /// not reach holds 0.
  final Map<String, int> packages;

  /// Each package the SDK brings into the app, which the app does not take itself, with the
  /// version resolved and its bytes, one share each.
  final Map<String, BroughtShare> brought;

  /// The SDK's packages together, which the gate reports and never compares: each is a share of
  /// its own.
  int get sdk => packages.values.sum;

  /// The figures the gate holds to the baseline, each a share: each package the workspace
  /// publishes, then each package the SDK brings.
  Map<String, int> get shares => {
    ...packages,
    for (final MapEntry(:key, :value) in brought.entries) key: value.bytes,
  };

  @override
  bool operator ==(Object other) =>
      other is AppSize &&
      other.flutter == flutter &&
      other.scenario == scenario &&
      other.snapshot == snapshot &&
      const MapEquality<String, int>().equals(other.packages, packages) &&
      const MapEquality<String, BroughtShare>().equals(other.brought, brought);

  @override
  int get hashCode => Object.hash(
    flutter,
    scenario,
    snapshot,
    const MapEquality<String, int>().hash(packages),
    const MapEquality<String, BroughtShare>().hash(brought),
  );

  @override
  String toString() =>
      'AppSize($flutter, scenario $scenario, sdk: $sdk, brought: $brought)';
}

Map<String, T> _sorted<T>(Map<String, T> figures) => {
  for (final name in figures.keys.toList()..sort())
    if (figures[name] case final T figure) name: figure,
};
