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
import 'segment_mode.dart';
import 'slope_info.dart';
import 'surface_info.dart';
import 'trail_difficulty_info.dart';
import 'way_type_info.dart';

/// One server-computed mode option for a proposed import segment: either the
/// routed (directions) reproduction or the faithful (linestring) reproduction
/// of a source sub-track. Carries the defining geometry plus every
/// geometry-derived metric, mirroring the persisted segment shape so a reviewer
/// sees what a confirmed segment would carry. The confirm step recomputes every
/// metric itself, and routes a `directions` segment again, whether or not the
/// recommendation was accepted unchanged.
final class ProposedCandidate {
  /// Creates a `ProposedCandidate` from the properties it is given.
  const ProposedCandidate({
    required this.mode,
    required this.geojson,
    this.distance,
    this.duration,
    this.ascent,
    this.descent,
    this.altitude_min,
    this.altitude_max,
    this.gradient_min,
    this.gradient_max,
    this.slope_info,
    this.surface_info,
    this.trail_difficulty_info,
    this.way_type_info,
  });

  /// How the segment's path is defined, which decides what `geojson` must
  /// carry: `directions` routes between the waypoints of a MultiPoint,
  /// `linestring` keeps the drawn line rather than routing it.
  final SegmentMode mode;

  /// GeoJSON Geometry for this candidate. For directions it is the canonical
  /// GeometryCollection of the routed LineString plus the waypoint MultiPoint;
  /// for linestring it is the source's line, simplified to remove GPS jitter
  /// and resampled for its elevation profile, and it is a GeometryCollection
  /// holding that LineString and the source's own vertices as a MultiPoint when
  /// the resampling added points and those vertices number fewer than the
  /// line's sample budget `ItinerarySegment.geojson` states. Any other line, a
  /// dense recorded track among them, is the bare resampled LineString.
  final rfc7946.GeoJsonGeometry geojson;

  /// Candidate distance in meters. Null when not computed.
  final core.double? distance;

  /// Candidate duration in seconds, computed from the geometry at the segment's
  /// `speed` when the source's timestamps gave one, and at the activity's
  /// default speed otherwise. Null when not computed.
  final core.double? duration;

  /// Total elevation gain along the candidate, in meters. Null when the
  /// geometry has no elevation data (2D) or the metric was not computed.
  final core.int? ascent;

  /// Total elevation loss along the candidate, in meters. Null when the
  /// geometry has no elevation data (2D) or the metric was not computed.
  final core.int? descent;

  /// Lowest altitude reached on the candidate, in meters above sea level. Null
  /// when the geometry has no elevation data (2D) or the metric was not
  /// computed.
  final core.int? altitude_min;

  /// Highest altitude reached on the candidate, in meters above sea level. Null
  /// when the geometry has no elevation data (2D) or the metric was not
  /// computed.
  final core.int? altitude_max;

  /// Steepest descending gradient on the candidate, in degrees (negative). Null
  /// when the geometry has no elevation data (2D) or the metric was not
  /// computed. Bounded the way `gradient_max` is, and for the same reason.
  final core.double? gradient_min;

  /// Steepest ascending gradient on the candidate, in degrees (positive). Null
  /// when the geometry has no elevation data (2D) or the metric was not
  /// computed. Degrees rather than a percentage, so the range is open at both
  /// ends of the vertical: 90 would be a cliff face and no terrain reaches it.
  final core.double? gradient_max;

  /// Slope angle stretches along the candidate geometry in degrees. Each entry
  /// references a coordinate index range. Null when the metric was not
  /// computed, which is the case for a candidate with no elevation data. Never
  /// an empty array, matching how a persisted segment reports the same metric.
  final core.List<SlopeInfo>? slope_info;

  /// Surface type stretches along the candidate geometry. Each entry references
  /// a coordinate index range. Null when the routing graph carries no surface
  /// data or the metric was not computed. Never an empty array, matching how a
  /// persisted segment reports the same metric.
  final core.List<SurfaceInfo>? surface_info;

  /// Trail difficulty stretches along the candidate geometry, graded on the SAC
  /// hiking scale for walking activities and the mountain-biking scale for
  /// cycling ones. Each entry references a coordinate index range. Null when
  /// the routing graph carries no trail-difficulty data or the metric was not
  /// computed. Never an empty array, matching how a persisted segment reports
  /// the same metric.
  final core.List<TrailDifficultyInfo>? trail_difficulty_info;

  /// Way type stretches along the candidate geometry. Each entry references a
  /// coordinate index range. Null when the routing graph carries no way-type
  /// data or the metric was not computed. Never an empty array, matching how a
  /// persisted segment reports the same metric.
  final core.List<WayTypeInfo>? way_type_info;

  /// Reads a `ProposedCandidate` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ProposedCandidate fromJson(core.Object? json) {
    final map = wire.object(json);
    return ProposedCandidate(
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
      geojson: wire.field(map, 'geojson', wire.geometry),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      descent: wire.fieldOrNull(map, 'descent', wire.integer),
      altitude_min: wire.fieldOrNull(map, 'altitude_min', wire.integer),
      altitude_max: wire.fieldOrNull(map, 'altitude_max', wire.integer),
      gradient_min: wire.fieldOrNull(map, 'gradient_min', wire.number),
      gradient_max: wire.fieldOrNull(map, 'gradient_max', wire.number),
      slope_info: wire.fieldOrNull(
        map,
        'slope_info',
        wire.listOf(SlopeInfo.fromJson),
      ),
      surface_info: wire.fieldOrNull(
        map,
        'surface_info',
        wire.listOf(SurfaceInfo.fromJson),
      ),
      trail_difficulty_info: wire.fieldOrNull(
        map,
        'trail_difficulty_info',
        wire.listOf(TrailDifficultyInfo.fromJson),
      ),
      way_type_info: wire.fieldOrNull(
        map,
        'way_type_info',
        wire.listOf(WayTypeInfo.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'mode': mode,
    'geojson': geojson.toJson(),
    'distance': ?distance,
    'duration': ?duration,
    'ascent': ?ascent,
    'descent': ?descent,
    'altitude_min': ?altitude_min,
    'altitude_max': ?altitude_max,
    'gradient_min': ?gradient_min,
    'gradient_max': ?gradient_max,
    'slope_info': ?wire.orNull(
      slope_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'surface_info': ?wire.orNull(
      surface_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'trail_difficulty_info': ?wire.orNull(
      trail_difficulty_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'way_type_info': ?wire.orNull(
      way_type_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ProposedCandidate &&
          other.mode == mode &&
          other.geojson == geojson &&
          other.distance == distance &&
          other.duration == duration &&
          other.ascent == ascent &&
          other.descent == descent &&
          other.altitude_min == altitude_min &&
          other.altitude_max == altitude_max &&
          other.gradient_min == gradient_min &&
          other.gradient_max == gradient_max &&
          wire.same(other.slope_info, slope_info) &&
          wire.same(other.surface_info, surface_info) &&
          wire.same(other.trail_difficulty_info, trail_difficulty_info) &&
          wire.same(other.way_type_info, way_type_info));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    mode,
    geojson,
    distance,
    duration,
    ascent,
    descent,
    altitude_min,
    altitude_max,
    gradient_min,
    gradient_max,
    wire.hashOf(slope_info),
    wire.hashOf(surface_info),
    wire.hashOf(trail_difficulty_info),
    wire.hashOf(way_type_info),
  ]);
}
