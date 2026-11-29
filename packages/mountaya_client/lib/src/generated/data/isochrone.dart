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

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;

/// A single isochrone polygon with its associated range value and metadata.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class Isochrone {
  /// Creates an `Isochrone` from the properties it is given.
  const Isochrone({
    this.value,
    this.area,
    this.reachFactor,
    this.center,
    this.geometry,
  });

  /// The requested range value this polygon was computed for, in seconds or
  /// meters as the input range type says.
  final core.double? value;

  /// Area of the isochrone polygon in square meters. Null when the routing
  /// provider did not report it for this polygon.
  final core.double? area;

  /// How much of the theoretically reachable ground the isochrone actually
  /// covers, from 0 to 1. The theoretical area is the circle the same travel
  /// budget would cover with no network and no terrain in the way, so a value
  /// near 1 means the network radiates freely from the origin and a low value
  /// means it is constrained: a valley floor, a coastline, a single road out.
  /// Null when the routing provider did not report it for this polygon.
  final core.double? reachFactor;

  /// Center point of the isochrone as [longitude, latitude] (WGS 84). Null when
  /// the routing provider reports no center for this isochrone: the value is
  /// forwarded verbatim from the provider's response and is not reconstructed
  /// from the input location, so its absence is reported as null rather than as
  /// an empty array.
  final core.List<core.double>? center;

  /// Polygon geometry of the isochrone.
  final rfc7946.GeoJsonGeometry? geometry;

  /// Reads an `Isochrone` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Isochrone fromJson(core.Object? json) {
    final map = wire.object(json);
    return Isochrone(
      value: wire.fieldOrNull(map, 'value', wire.number),
      area: wire.fieldOrNull(map, 'area', wire.number),
      reachFactor: wire.fieldOrNull(map, 'reachFactor', wire.number),
      center: wire.fieldOrNull(map, 'center', wire.listOf(wire.number)),
      geometry: wire.fieldOrNull(map, 'geometry', wire.geometry),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'value': ?value,
    'area': ?area,
    'reachFactor': ?reachFactor,
    'center': ?center,
    'geometry': ?geometry?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Isochrone &&
          other.value == value &&
          other.area == area &&
          other.reachFactor == reachFactor &&
          wire.same(other.center, center) &&
          other.geometry == geometry);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    value,
    area,
    reachFactor,
    wire.hashOf(center),
    geometry,
  ]);
}
