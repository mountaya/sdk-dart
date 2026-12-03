// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collection_count.dart';
import 'matched_field.dart';

/// A lightweight collection reference returned by the collections target.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class CollectionSearchResult {
  /// Creates a `CollectionSearchResult` from the properties it is given.
  const CollectionSearchResult({
    this.id,
    this.name,
    this.description,
    this.count,
    this.bounds,
    this.isPrivate,
    this.organizationId,
    this.score,
    this.matchedField,
  });

  /// Collection identifier.
  final core.String? id;

  /// Display name of the collection.
  final core.String? name;

  /// Free-text description of the collection. Null when it has none.
  final core.String? description;

  /// Aggregate counts for the collection.
  final CollectionCount? count;

  /// Bounding box of the collection's itineraries as [west, south, east,
  /// north], measured as the caller sees them: the same box as the `bbox` of
  /// the collection's tile specification, so one across the antimeridian has
  /// west greater than east. It covers itineraries only, never a zone. Under a
  /// session token minted without `user_id`, the public itineraries as last
  /// published, of owners whose agreement includes Map Publishing; under one
  /// naming a member, the drafts of the itineraries that member reaches. Null
  /// when none is drawn for the caller.
  final core.List<core.double>? bounds;

  /// Whether the collection is private. A private collection is reached only
  /// with a key of the organization that owns it; no other organization's key
  /// reaches it, even with its id. A public one ('anyone with the link') is
  /// also readable by id with any other organization's key, but is never listed
  /// in another organization's search results.
  final core.bool? isPrivate;

  /// Identifier of the organization that owns this collection. Null for a
  /// personal collection, made from an individual account and owned by no
  /// organization.
  final core.String? organizationId;

  /// Relevance rank over the collection's name and description, always greater
  /// than 0, higher being a better match; a match in the name weighs twice one
  /// in the description. It orders the collections section of ONE response and
  /// nothing more. The value comes from whichever of two ranking passes
  /// produced the match: a full-text rank, which is unbounded above though in
  /// practice below 1, or, when the full-text pass matches nothing and the
  /// query is at least two characters long, a fuzzy similarity of the name
  /// alone, between 0.3 and 1, the match then being in the name (`matchedField`
  /// is `NAME`). The two scales differ, so a score is not comparable across
  /// responses, across targets, or against a fixed threshold.
  final core.double? score;

  /// Field that produced the match.
  final MatchedField? matchedField;

  /// Reads a `CollectionSearchResult` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionSearchResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionSearchResult(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      count: wire.fieldOrNull(map, 'count', CollectionCount.fromJson),
      bounds: wire.fieldOrNull(map, 'bounds', wire.listOf(wire.number)),
      isPrivate: wire.fieldOrNull(map, 'isPrivate', wire.boolean),
      organizationId: wire.fieldOrNull(map, 'organizationId', wire.string),
      score: wire.fieldOrNull(map, 'score', wire.number),
      matchedField: wire.fieldOrNull(
        map,
        'matchedField',
        MatchedField.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'description': ?description,
    'count': ?count?.toJson(),
    'bounds': ?bounds,
    'isPrivate': ?isPrivate,
    'organizationId': ?organizationId,
    'score': ?score,
    'matchedField': ?matchedField,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionSearchResult &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.count == count &&
          wire.same(other.bounds, bounds) &&
          other.isPrivate == isPrivate &&
          other.organizationId == organizationId &&
          other.score == score &&
          other.matchedField == matchedField);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    name,
    description,
    count,
    wire.hashOf(bounds),
    isPrivate,
    organizationId,
    score,
    matchedField,
  ]);
}
