import 'dart:io';

import 'package:path/path.dart' as p;

/// Where the contract is read from: `MOUNTAYA_SCHEMAS_DIR`, or the `schemas` checkout beside
/// this repository.
final class ContractCheckout {
  ContractCheckout._(this.directory);

  /// The checkout's root, the directory holding `sdk/registry.yaml`.
  final Directory directory;

  /// The `sdk/` directory of the checkout.
  String get sdk => p.join(directory.path, 'sdk');

  /// The checkout, or `null` where none is found.
  ///
  /// `MOUNTAYA_SCHEMAS_DIR` wins where it is set. Otherwise the repository's root is found by
  /// walking up from the working directory to the `pubspec.yaml` that declares the workspace,
  /// and the checkout is `../schemas` beside it.
  static ContractCheckout? locate() {
    final named = Platform.environment['MOUNTAYA_SCHEMAS_DIR'];
    if (named != null && named.trim().isNotEmpty) {
      final directory = Directory(named);
      return _holdsRegistry(directory) ? ContractCheckout._(directory) : null;
    }
    final root = repositoryRoot();
    if (root == null) return null;
    final directory = Directory(
      p.normalize(p.join(root.path, '..', 'schemas')),
    );
    return _holdsRegistry(directory) ? ContractCheckout._(directory) : null;
  }

  /// Whether a run must find the checkout: `mise run ci` sets `MOUNTAYA_REQUIRE_SCHEMAS`, and a
  /// plain `dart test` tolerates its absence.
  static bool get isRequired {
    final value = Platform.environment['MOUNTAYA_REQUIRE_SCHEMAS'];
    return value != null && value.isNotEmpty && value != '0';
  }

  /// The repository's root: the nearest directory above the working directory whose
  /// `pubspec.yaml` declares the workspace.
  static Directory? repositoryRoot() {
    var directory = Directory.current.absolute;
    while (true) {
      final pubspec = File(p.join(directory.path, 'pubspec.yaml'));
      if (pubspec.existsSync() &&
          pubspec.readAsStringSync().contains('\nworkspace:')) {
        return directory;
      }
      final parent = directory.parent;
      if (parent.path == directory.path) return null;
      directory = parent;
    }
  }

  static bool _holdsRegistry(Directory directory) =>
      File(p.join(directory.path, 'sdk', 'registry.yaml')).existsSync();
}
