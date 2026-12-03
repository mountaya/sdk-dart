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

/// Identifiers of the itineraries to add to a collection. Adding an itinerary
/// that is already a member is a no-op rather than a conflict.
final class CollectionItinerariesAddParams {
  /// Creates a `CollectionItinerariesAddParams` from the properties it is
  /// given.
  const CollectionItinerariesAddParams({required this.itinerary_ids});

  /// The itineraries to file into the collection. Every one is resolved and
  /// authorized before any membership is written, so the call succeeds or fails
  /// as a whole. A repeated identifier is collapsed rather than refused, which
  /// is the same answer as naming one that is already a member, and an empty
  /// array is a successful call that changes nothing.
  ///
  /// The bound sits far above any set a person can select in the studio. It
  /// exists because each identifier costs an authorization lookup and a
  /// membership write, so an unbounded array is an unbounded amount of work
  /// bought with one request. Over the bound is a validation error, never a
  /// truncation: silently dropping identifiers would report a collection the
  /// caller does not have.
  final core.List<core.String> itinerary_ids;

  /// Reads a `CollectionItinerariesAddParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionItinerariesAddParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionItinerariesAddParams(
      itinerary_ids: wire.field(map, 'itinerary_ids', wire.listOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'itinerary_ids': itinerary_ids,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionItinerariesAddParams &&
          wire.same(other.itinerary_ids, itinerary_ids));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(itinerary_ids)]);
}
