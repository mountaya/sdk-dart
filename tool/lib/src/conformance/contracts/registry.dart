import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'contract_checkout.dart';

/// One capability of `sdk/registry.yaml`.
final class RegistryEntry {
  /// An entry as the registry states it.
  const RegistryEntry({
    required this.id,
    required this.layer,
    required this.api,
    required this.rule,
    required this.fixture,
    this.published,
    this.isPublishedScoped = false,
  });

  /// The stable, dotted id a report is keyed on.
  final String id;

  /// `transport`, `geo`, `map` or `studio`.
  final String layer;

  /// Whether the capability is a public surface a consumer calls.
  final bool api;

  /// The one sentence the registry states.
  final String rule;

  /// The fixture's path, relative to `sdk/fixtures/`.
  final String fixture;

  /// This SDK's column of the entry's `published`: the public declarations a consumer calls for the
  /// capability, each spelled exactly as `tool/api/*.txt` prints it, `Name` for a type, `name` for
  /// a top-level function or constant table and `Type.member` for a member (`ApiException.status`),
  /// in the registry's order.
  ///
  /// `null` where the column is no list: an internal rule's, the studio's and every entry stating
  /// no `published`, and a column written `scoped` ([isPublishedScoped]).
  final List<String>? published;

  /// Whether this SDK's column is `scoped`, which the registry writes only where this SDK scopes
  /// the capability.
  final bool isPublishedScoped;
}

/// The SDK whose column of `published` this repository reads.
const String publishedColumn = 'dart';

/// The SDKs a `published` mapping names, each its own column, and nothing else.
const List<String> publishedColumns = ['typescript', 'dart', 'swift', 'kotlin'];

/// The registry's `published` of the entry [id], [value] as the YAML reads, as this SDK's column:
/// its names, or `scoped`, or neither where the entry states none.
///
/// Throws a [FormatException] for a `published` that is no mapping of the SDKs' columns, the
/// flat list the registry wrote before its column per SDK among them, for a mapping whose keys
/// are not the four [publishedColumns], and for a Dart column that is neither `scoped` nor a list
/// of names.
({List<String>? names, bool scoped}) readPublishedColumn(
  String id,
  Object? value,
) {
  switch (value) {
    case null:
      return (names: null, scoped: false);
    case final Map<Object?, Object?> columns:
      final keys = {for (final key in columns.keys) '$key'};
      if (keys.length != publishedColumns.length ||
          !publishedColumns.every(keys.contains)) {
        throw FormatException(
          '`$id` maps `published` by ${(keys.toList()..sort()).join(', ')}, where the registry '
          'writes exactly ${publishedColumns.join(', ')}',
        );
      }
      return switch (columns[publishedColumn]) {
        'scoped' => (names: null, scoped: true),
        final List<Object?> names when names.every((name) => name is String) =>
          (names: names.cast<String>().toList(), scoped: false),
        _ => throw FormatException(
          '`$id` writes its `$publishedColumn` column of `published` as neither `scoped` nor '
          'a list of names',
        ),
      };
    default:
      throw FormatException(
        '`$id` writes `published` as no mapping of the SDKs\' columns, '
        '${publishedColumns.join(', ')}',
      );
  }
}

/// The contract's registry: every capability an SDK implements, and its version.
final class Registry {
  Registry._(this.version, this.entries);

  /// The version of the registry's content, which a report is keyed on.
  final int version;

  /// Every entry, in the registry's order.
  final List<RegistryEntry> entries;

  /// The entry with [id], or `null` where the registry names none.
  RegistryEntry? entry(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  static final Map<String, Registry> _loaded = {};

  /// The registry of [checkout], read once per run.
  static Registry load(ContractCheckout checkout) =>
      _loaded.putIfAbsent(checkout.sdk, () {
        final source = File(p.join(checkout.sdk, 'registry.yaml'))
            .readAsStringSync();
        final document = loadYaml(source) as YamlMap;
        final capabilities = document['capabilities'] as YamlList;
        final entries = <RegistryEntry>[];
        for (final item in capabilities.cast<YamlMap>()) {
          final id = item['id'] as String;
          final published = readPublishedColumn(id, item['published']);
          entries.add(
            RegistryEntry(
              id: id,
              layer: item['layer'] as String,
              api: item['api'] as bool,
              rule: (item['rule'] as String).trim(),
              fixture: item['fixture'] as String,
              published: published.names,
              isPublishedScoped: published.scoped,
            ),
          );
        }
        return Registry._(document['version'] as int, entries);
      });
}
