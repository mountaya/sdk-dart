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

/// Counts of the resources a collection contains. A collection holds
/// itineraries and zones, and both are counted, so a caller can size a
/// collection without fetching either listing.
final class CollectionCount {
  /// Creates a `CollectionCount` from the properties it is given.
  const CollectionCount({required this.itineraries, required this.zones});

  /// Number of itineraries tied to the collection.
  final core.int itineraries;

  /// Number of zones tied to the collection.
  final core.int zones;

  /// Reads a `CollectionCount` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollectionCount fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionCount(
      itineraries: wire.field(map, 'itineraries', wire.integer),
      zones: wire.field(map, 'zones', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'itineraries': itineraries,
    'zones': zones,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionCount &&
          other.itineraries == itineraries &&
          other.zones == zones);

  @core.override
  core.int get hashCode => core.Object.hashAll([itineraries, zones]);
}
