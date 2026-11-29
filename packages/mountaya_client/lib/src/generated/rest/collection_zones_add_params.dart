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

/// Identifiers of the zones to add to a collection. Adding a zone that is
/// already a member is a no-op rather than a conflict.
final class CollectionZonesAddParams {
  /// Creates a `CollectionZonesAddParams` from the properties it is given.
  const CollectionZonesAddParams({required this.zone_ids});

  /// The zones to file into the collection. Every one is resolved and
  /// authorized before any membership is written, so the call succeeds or fails
  /// as a whole. A repeated identifier is collapsed rather than refused, which
  /// is the same answer as naming one that is already a member, and an empty
  /// array is a successful call that changes nothing.
  ///
  /// The bound sits far above any set a person can select in the studio, and
  /// matches the itinerary twin. It exists because each identifier costs an
  /// authorization lookup and a membership write, so an unbounded array is an
  /// unbounded amount of work bought with one request. Over the bound is a
  /// validation error, never a truncation: silently dropping identifiers would
  /// report a collection the caller does not have.
  final core.List<core.String> zone_ids;

  /// Reads a `CollectionZonesAddParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionZonesAddParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionZonesAddParams(
      zone_ids: wire.field(map, 'zone_ids', wire.listOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'zone_ids': zone_ids};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionZonesAddParams &&
          wire.same(other.zone_ids, zone_ids));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(zone_ids)]);
}
