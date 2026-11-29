// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collection_search_result.dart';

/// Result of the collections target.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class CollectionsResult {
  /// Creates a `CollectionsResult` from the properties it is given.
  const CollectionsResult({this.count, this.collections});

  /// Number of collections returned: the length of `collections`, at most
  /// `limit`.
  final core.int? count;

  /// List of collection references ordered by relevance.
  final core.List<CollectionSearchResult>? collections;

  /// Reads a `CollectionsResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollectionsResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionsResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      collections: wire.fieldOrNull(
        map,
        'collections',
        wire.listOf(CollectionSearchResult.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'collections': ?wire.orNull(
      collections,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionsResult &&
          other.count == count &&
          wire.same(other.collections, collections));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([count, wire.hashOf(collections)]);
}
