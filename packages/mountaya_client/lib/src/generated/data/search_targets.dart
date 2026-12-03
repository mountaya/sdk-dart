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

/// Echo of the per-target enable flags. Mirrors SearchTargetsInput on the
/// output side so clients can drive UI from the result without re-reading the
/// request.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SearchTargets {
  /// Creates a `SearchTargets` from the properties it is given.
  const SearchTargets({
    this.places,
    this.pois,
    this.ways,
    this.itineraries,
    this.collections,
    this.zones,
  });

  /// Whether the places target was enabled.
  final core.bool? places;

  /// Whether the pois target was enabled.
  final core.bool? pois;

  /// Whether the ways target was enabled.
  final core.bool? ways;

  /// Whether the itineraries target was enabled.
  final core.bool? itineraries;

  /// Whether the collections target was enabled.
  final core.bool? collections;

  /// Whether the zones target was enabled.
  final core.bool? zones;

  /// Reads a `SearchTargets` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SearchTargets fromJson(core.Object? json) {
    final map = wire.object(json);
    return SearchTargets(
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
      (other is SearchTargets &&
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
