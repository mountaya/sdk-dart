// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Per-target enable flags for the unified search query.
final class SearchTargetsInput {
  /// Creates a `SearchTargetsInput` from the properties it is given.
  const SearchTargetsInput({
    this.places,
    this.pois,
    this.ways,
    this.itineraries,
    this.collections,
    this.zones,
  });

  /// Enable the geocoded places target.
  final core.bool? places;

  /// Enable the points-of-interest target.
  final core.bool? pois;

  /// Enable the named-ways target.
  final core.bool? ways;

  /// Enable the itineraries target.
  final core.bool? itineraries;

  /// Enable the collections target.
  final core.bool? collections;

  /// Enable the zones target.
  final core.bool? zones;

  /// Reads a `SearchTargetsInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SearchTargetsInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return SearchTargetsInput(
      places: wire.fieldOrNull(map, 'places', wire.boolean),
      pois: wire.fieldOrNull(map, 'pois', wire.boolean),
      ways: wire.fieldOrNull(map, 'ways', wire.boolean),
      itineraries: wire.fieldOrNull(map, 'itineraries', wire.boolean),
      collections: wire.fieldOrNull(map, 'collections', wire.boolean),
      zones: wire.fieldOrNull(map, 'zones', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'places': ?places,
    'pois': ?pois,
    'ways': ?ways,
    'itineraries': ?itineraries,
    'collections': ?collections,
    'zones': ?zones,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SearchTargetsInput &&
          other.places == places &&
          other.pois == pois &&
          other.ways == ways &&
          other.itineraries == itineraries &&
          other.collections == collections &&
          other.zones == zones);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    places,
    pois,
    ways,
    itineraries,
    collections,
    zones,
  ]);
}
