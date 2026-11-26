import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../conformance/contracts/contract_checkout.dart';
import '../../conformance/contracts/registry.dart';

/// The contract as the gates read it: the registry and its fixtures from the `schemas`
/// checkout, or nothing where the checkout is absent.
final class ContractReader {
  ContractReader._(this.checkout, this.registry);

  /// The checkout `MOUNTAYA_SCHEMAS_DIR` names, or the one beside the repository.
  factory ContractReader.locate() {
    final checkout = ContractCheckout.locate();
    return ContractReader._(
      checkout,
      checkout == null ? null : Registry.load(checkout),
    );
  }

  /// The checkout, or `null` where it is absent.
  final ContractCheckout? checkout;

  /// The registry, or `null` where the checkout is absent.
  final Registry? registry;

  /// Every capability's layer, by id; `null` where the checkout is absent.
  Map<String, String>? get capabilities => switch (registry) {
    null => null,
    final registry => {
      for (final entry in registry.entries) entry.id: entry.layer,
    },
  };

  /// Every capability's Dart column of `published`, by id, for the entries whose column is a list
  /// of names, an empty one included, each name spelled exactly as `tool/api/*.txt` prints it and
  /// in the registry's order; `null` where the checkout is absent.
  Map<String, List<String>>? get published => switch (registry) {
    null => null,
    final registry => {
      for (final entry in registry.entries) entry.id: ?entry.published,
    },
  };

  /// The ids whose Dart column of `published` is `scoped`; empty where the checkout is absent.
  Set<String> get publishedScoped => {
    for (final entry in registry?.entries ?? const <RegistryEntry>[])
      if (entry.isPublishedScoped) entry.id,
  };

  /// The ids the registry marks `api: true`; empty where the checkout is absent.
  Set<String> get publicCapabilities => {
    for (final entry in registry?.entries ?? const <RegistryEntry>[])
      if (entry.api) entry.id,
  };

  /// Every fixture's `constants` member, decoded, for the fixtures the registry names.
  List<Object?> get fixtureConstants {
    final checkout = this.checkout;
    final registry = this.registry;
    if (checkout == null || registry == null) return const [];
    return [
      for (final entry in registry.entries)
        if (File(p.join(checkout.sdk, 'fixtures', entry.fixture))
            case final file when file.existsSync())
          if (jsonDecode(file.readAsStringSync()) case {
            'constants': final constants,
          })
            constants,
    ];
  }
}
