// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;

/// Buffered-area input combining a GeoJSON geometry with a radial buffer
/// distance in meters. The buffer expands the geometry into a search area for
/// the POI query.
final class BufferedAreaInput {
  /// Creates a `BufferedAreaInput` from the properties it is given.
  const BufferedAreaInput({required this.geometry, required this.bufferMeters});

  /// GeoJSON LineString or Polygon used as the spine of the buffered area. It
  /// carries 2 to 10,000 positions, a Polygon's holes counting toward that
  /// total, and the line, or a Polygon's outer ring, is at most 500 km long.
  /// Any other type, or a geometry outside those bounds, is VALIDATION_FAILED
  /// at or below ["input", "buffered", "geometry"].
  final rfc7946.GeoJsonGeometry geometry;

  /// Radial buffer distance in meters used to expand the geometry. Must be
  /// between 1 and 5000 (VALIDATION_FAILED at ["input", "buffered",
  /// "bufferMeters"] otherwise).
  final core.double bufferMeters;

  /// Reads a `BufferedAreaInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static BufferedAreaInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return BufferedAreaInput(
      geometry: wire.field(map, 'geometry', wire.geometry),
      bufferMeters: wire.field(map, 'bufferMeters', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'geometry': geometry.toJson(),
    'bufferMeters': bufferMeters,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BufferedAreaInput &&
          other.geometry == geometry &&
          other.bufferMeters == bufferMeters);

  @core.override
  core.int get hashCode => core.Object.hashAll([geometry, bufferMeters]);
}
