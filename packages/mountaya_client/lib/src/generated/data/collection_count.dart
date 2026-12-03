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

/// Aggregate counts for a collection returned by the collections target.
/// Modelled as an object (rather than a flat scalar) so a further count can be
/// added without a breaking change. Mirrors `CollectionCount` on the REST
/// resource field for field, so one collection reports the same totals through
/// either API.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class CollectionCount {
  /// Creates a `CollectionCount` from the properties it is given.
  const CollectionCount({this.itineraries, this.zones});

  /// Total number of itineraries contained in the collection.
  final core.int? itineraries;

  /// Total number of zones contained in the collection.
  final core.int? zones;

  /// Reads a `CollectionCount` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollectionCount fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionCount(
      itineraries: wire.fieldOrNull(map, 'itineraries', wire.integer),
      zones: wire.fieldOrNull(map, 'zones', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'itineraries': ?itineraries,
    'zones': ?zones,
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
