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

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;

/// A zone's area, as a GeoJSON Feature (RFC 7946) whose geometry is a single
/// Polygon. Every zone mode stores one: a circle, a sector or a sensor
/// footprint is the polygon that traces it. A feature carrying any other
/// geometry, a `null` geometry included, is refused with a `400` naming
/// `geojson.geometry`.
final class ZoneFeature {
  /// Creates a `ZoneFeature` from the properties it is given.
  const ZoneFeature({
    this.id,
    required this.geometry,
    required this.properties,
  });

  /// Discriminator for the GeoJSON object type. Always `Feature`.
  ///
  /// It is always `Feature`, which the type writes itself.
  core.String get type => 'Feature';

  /// The zone's id. On a read it is always present and equals the zone's own
  /// `id`. On a create it is optional: a UUID sent here becomes the zone's id,
  /// and the server mints one when it is omitted. A UUID another zone already
  /// has is a `409`. On an update it is ignored.
  final core.String? id;

  /// The zone's area. Positions are `[longitude, latitude]`; an optional third
  /// value is accepted and not kept, because a zone is a region on the ground.
  ///
  /// Latitude runs from -90 to 90. Longitude runs from -360 to 360, a turn
  /// wider than a point's, so that a ring crossing the antimeridian stays one
  /// ring: its longitudes are counted on past 180, or below -180, and no two
  /// neighbours stand on opposite edges of the map. `[179.5, -17]` followed by
  /// `[180.4, -17]` is nine tenths of a degree of ring. Written `[179.5, -17]`
  /// then `[-179.6, -17]`, the same two places are joined the other way round
  /// the world. The area is stored and returned with the longitudes it was
  /// written with.
  final rfc7946.GeoJsonPolygon geometry;

  /// Free-form properties. They are accepted and not kept, since a zone's own
  /// fields carry what it says about itself, so a read returns an empty object.
  /// At most 64 fields and 16 KiB as sent.
  final core.Map<core.String, core.Object?> properties;

  /// Reads a `ZoneFeature` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZoneFeature fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneFeature(
      id: wire.fieldOrNull(map, 'id', wire.string),
      geometry: wire.field(
        map,
        'geometry',
        wire.geometryOf<rfc7946.GeoJsonPolygon>,
      ),
      properties: wire.field(map, 'properties', wire.mapOf(wire.any)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'id': ?id,
    'geometry': geometry.toJson(),
    'properties': properties,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneFeature &&
          other.id == id &&
          other.geometry == geometry &&
          wire.same(other.properties, properties));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([id, geometry, wire.hashOf(properties)]);
}
