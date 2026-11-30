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
import 'metric_range.dart';

/// One segment of an itinerary: a single routed or drawn leg, with its geometry
/// and the elevation figures computed for it.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ItinerarySegment {
  /// Creates an `ItinerarySegment` from the properties it is given.
  const ItinerarySegment({
    this.id,
    this.name,
    this.description,
    this.position,
    this.groupId,
    this.distance,
    this.duration,
    this.ascent,
    this.descent,
    this.altitude,
    this.gradient,
    this.geometry,
  });

  /// Segment identifier.
  final core.String? id;

  /// Display name of the segment. Example: "Day 1".
  final core.String? name;

  /// Free-text description of the segment. Null when it has none.
  final core.String? description;

  /// Zero-based position of the segment within the itinerary's ordered chain.
  final core.int? position;

  /// Identifier of the segment group this segment belongs to, matching an entry
  /// of the itinerary's `groups`; null when the segment belongs to none.
  /// Grouping is presentation only and never changes the segment itself.
  final core.String? groupId;

  /// Segment distance in meters; null when the segment has not been computed.
  final core.double? distance;

  /// Segment duration in seconds; null when the segment has not been computed.
  final core.double? duration;

  /// Elevation gain along the segment in meters; null when unknown.
  final core.int? ascent;

  /// Elevation loss along the segment in meters; null when unknown.
  final core.int? descent;

  /// Altitude range along the segment in meters above sea level; null when the
  /// segment carries no elevation data.
  final MetricRange? altitude;

  /// Gradient range along the segment in degrees, positive uphill and negative
  /// downhill; null when the segment carries no elevation data.
  final MetricRange? gradient;

  /// GeoJSON Geometry object for the segment path; null when the segment has no
  /// geometry yet. It is one of two shapes. A drawn segment is a bare
  /// LineString, simplified and resampled to about one position every 50 m. A
  /// routed segment is a GeometryCollection holding the routed LineString and a
  /// MultiPoint of the waypoints it was routed through, and so is a drawn one
  /// when resampling added positions between the vertices it was drawn with and
  /// those vertices number fewer than its sample budget, one position per 50 m
  /// of its distance plus two, never fewer than 400 and never more than 4,000:
  /// its MultiPoint then holds the vertices drawn. A dense recorded track is
  /// therefore a bare LineString even where resampling filled a gap in it. A
  /// collection of one member is never sent.
  ///
  /// Each position is [longitude, latitude, altitude] once the segment's
  /// elevation has been read, and [longitude, latitude] otherwise. To reason
  /// about the ground the segment covers with terrainProfile or
  /// analyzeGeometry, take the LineString, the geometry itself or the
  /// collection's LineString member, and send its positions reduced to
  /// [longitude, latitude] as their `coordinates`: both take exactly two
  /// numbers per position and at most 10,000 positions, so a longer line is
  /// sent in parts.
  final rfc7946.GeoJsonGeometry? geometry;

  /// Reads an `ItinerarySegment` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItinerarySegment fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegment(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      position: wire.fieldOrNull(map, 'position', wire.integer),
      groupId: wire.fieldOrNull(map, 'groupId', wire.string),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      descent: wire.fieldOrNull(map, 'descent', wire.integer),
      altitude: wire.fieldOrNull(map, 'altitude', MetricRange.fromJson),
      gradient: wire.fieldOrNull(map, 'gradient', MetricRange.fromJson),
      geometry: wire.fieldOrNull(map, 'geometry', wire.geometry),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'description': ?description,
    'position': ?position,
    'groupId': ?groupId,
    'distance': ?distance,
    'duration': ?duration,
    'ascent': ?ascent,
    'descent': ?descent,
    'altitude': ?altitude?.toJson(),
    'gradient': ?gradient?.toJson(),
    'geometry': ?geometry?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegment &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.position == position &&
          other.groupId == groupId &&
          other.distance == distance &&
          other.duration == duration &&
          other.ascent == ascent &&
          other.descent == descent &&
          other.altitude == altitude &&
          other.gradient == gradient &&
          other.geometry == geometry);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    name,
    description,
    position,
    groupId,
    distance,
    duration,
    ascent,
    descent,
    altitude,
    gradient,
    geometry,
  ]);
}
