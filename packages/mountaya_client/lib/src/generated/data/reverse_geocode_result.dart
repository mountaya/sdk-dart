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
import 'place.dart';

/// Result of a reverse geocoding query.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ReverseGeocodeResult {
  /// Creates a `ReverseGeocodeResult` from the properties it is given.
  const ReverseGeocodeResult({this.point, this.places, this.count});

  /// Echo of the anchor [longitude, latitude] point used for the lookup.
  final core.List<core.double>? point;

  /// List of named places, in the order the geocoder returns them for the
  /// point.
  final core.List<Place>? places;

  /// Number of places returned: the length of `places`, at most `limit`.
  final core.int? count;

  /// Reads a `ReverseGeocodeResult` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ReverseGeocodeResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ReverseGeocodeResult(
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      places: wire.fieldOrNull(map, 'places', wire.listOf(Place.fromJson)),
      count: wire.fieldOrNull(map, 'count', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'point': ?point,
    'places': ?wire.orNull(places, (v0) => [for (final e0 in v0) e0.toJson()]),
    'count': ?count,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ReverseGeocodeResult &&
          wire.same(other.point, point) &&
          wire.same(other.places, places) &&
          other.count == count);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(point), wire.hashOf(places), count]);
}
