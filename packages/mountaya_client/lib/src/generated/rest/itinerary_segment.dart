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
import 'itinerary_directions_step.dart';
import 'relation_to_user.dart';
import 'road_access_info.dart';
import 'segment_mode.dart';
import 'slope_info.dart';
import 'speed_info.dart';
import 'surface_info.dart';
import 'trail_difficulty_info.dart';
import 'way_type_info.dart';

/// A segment within an itinerary, representing a single routed or freehand
/// path. Carries its schedule, geometry, and all geometry-derived metrics. The
/// activity is shared by the whole itinerary; segments form a connected chain
/// ordered by their zero-based position.
final class ItinerarySegment {
  /// Creates an `ItinerarySegment` from the properties it is given.
  const ItinerarySegment({
    required this.altitude_max,
    required this.altitude_min,
    required this.ascent,
    required this.color,
    required this.created_at,
    required this.created_by,
    required this.descent,
    required this.description,
    required this.distance,
    required this.duration,
    required this.geojson,
    required this.gradient_max,
    required this.gradient_min,
    required this.group_id,
    required this.id,
    required this.itinerary_id,
    required this.mode,
    required this.name,
    required this.position,
    required this.revision,
    required this.road_access_info,
    required this.slope_info,
    required this.speed,
    required this.speed_info,
    required this.start_at,
    required this.steps,
    required this.surface_info,
    required this.trail_difficulty_info,
    required this.way_type_info,
  });

  /// Highest altitude reached on the segment, in meters above sea level. Null
  /// when the segment geometry has no elevation data (2D) or when the metric
  /// was not computed.
  final core.int? altitude_max;

  /// Lowest altitude reached on the segment, in meters above sea level. Null
  /// when the segment geometry has no elevation data (2D) or when the metric
  /// was not computed.
  final core.int? altitude_min;

  /// Total elevation gain along the segment, in meters. Null when the segment
  /// geometry has no elevation data (2D) or when the metric was not computed.
  final core.int? ascent;

  /// Hex color code for rendering this segment on the map. Always the six-digit
  /// lowercase form, whichever form was written. Null when using the default
  /// activity color.
  final core.String? color;

  /// Timestamp of the segment's creation.
  final core.DateTime created_at;

  /// The user who created the segment. It is the author rather than the last
  /// editor, and it does not move when another member edits the segment.
  final RelationToUser created_by;

  /// Total elevation loss along the segment, in meters. Null when the segment
  /// geometry has no elevation data (2D) or when the metric was not computed.
  final core.int? descent;

  /// Free-text description of the segment. Null when it has none.
  final core.String? description;

  /// Total distance of the segment in meters, measured as the planimetric
  /// great-circle length of the geojson geometry. Elevation is ignored, and
  /// routed and freehand segments are measured identically, so summing the
  /// geometry's vertices independently reproduces this value. Null when not
  /// computed.
  final core.double? distance;

  /// Estimated travel duration of the segment in seconds, computed from the
  /// geometry and speed. Null when not computed.
  final core.double? duration;

  /// GeoJSON Geometry object representing the segment path. A `directions`
  /// segment is a GeometryCollection holding the routed LineString and a
  /// MultiPoint of the waypoints it was routed through. A `linestring` segment
  /// is the bare LineString as kept, simplified and resampled, unless
  /// resampling added positions between the vertices drawn and those vertices
  /// number fewer than the line's sample budget: one position per 50 m of its
  /// `distance`, plus two, never fewer than 400 and never more than 4,000. Then
  /// it is a GeometryCollection holding that LineString and a MultiPoint of the
  /// vertices drawn. A dense recorded track, drawn with as many vertices as its
  /// budget or more, is therefore the bare resampled LineString even where
  /// resampling filled a gap in it: a bare LineString does not say the line was
  /// never resampled. A geometry is never sent as a collection of one member.
  /// Every shape read here is one the segment writes accept, and each write
  /// reads it the way its `geojson` describes. A `directions` segment's routed
  /// LineString is stored at the full length the route was computed at,
  /// whatever its number of positions: a write reads and counts only the
  /// MultiPoint beside it, so the 10,000 positions a write takes never refuse a
  /// routed segment sent back as read. The indexes in `road_access_info`,
  /// `slope_info`, `speed_info`, `surface_info`, `trail_difficulty_info` and
  /// `way_type_info` count positions of the LineString. Null when the segment
  /// has no geometry yet.
  final rfc7946.GeoJsonGeometry? geojson;

  /// Steepest ascending gradient on the segment, in degrees (positive). Null
  /// when the segment geometry has no elevation data (2D) or when the metric
  /// was not computed. Degrees rather than a percentage, so the range is open
  /// at both ends of the vertical: 90 would be a cliff face and no terrain
  /// reaches it.
  final core.double? gradient_max;

  /// Steepest descending gradient on the segment, in degrees (negative). Null
  /// when the segment geometry has no elevation data (2D) or when the metric
  /// was not computed. Bounded the way `gradient_max` is, and for the same
  /// reason.
  final core.double? gradient_min;

  /// Identifier of the segment group this segment belongs to, or null when it
  /// belongs to none. A group is presentation only: it overrides the name,
  /// color, and speed shown for a contiguous run of segments on the elevation
  /// profile, and never changes the segments themselves. Resolve it against the
  /// itinerary's groups array.
  final core.String? group_id;

  /// Unique identifier of the segment.
  final core.String id;

  /// Identifier of the parent itinerary.
  final core.String itinerary_id;

  /// How the segment's path is defined, which decides what `geojson` must
  /// carry: `directions` routes between the waypoints of a MultiPoint,
  /// `linestring` keeps the drawn line rather than routing it.
  final SegmentMode mode;

  /// Display name of the segment.
  final core.String name;

  /// Zero-based position of the segment within its parent itinerary's chain.
  /// Always server-assigned and never accepted as an input: creating,
  /// inserting, merging, splitting, or deleting a segment renumbers the whole
  /// chain so positions stay consecutive from zero.
  ///
  /// The server writes it, and a request never sends it.
  final core.int position;

  /// Revision number of the segment, incremented on each change written to it.
  /// Dissolving a group writes none: when a group is deleted, or dissolved
  /// because a merge or a delete left it with one member, each former member's
  /// `group_id` becomes null while its `revision` stays. A consumer holding an
  /// older copy compares it with the `revision` a change frame carries; no
  /// request takes it.
  final core.int revision;

  /// The stretches of the segment geometry that follow a way carrying an access
  /// restriction, each with every restriction tagged there. Each entry
  /// references a coordinate index range. `permissive`, `agricultural` and
  /// `forestry` stretches are listed too, as information. An empty array when
  /// the geometry was analysed and no way along it carries a restriction. Null
  /// when it was never analysed: a segment with no geometry, a segment of an
  /// activity the routing engine does not classify, and, until Mountaya has
  /// analysed it, a segment stored before its access restrictions were
  /// recorded. Unlike the terrain analysis it is answered to every reader, a
  /// share token and a publishable key of an organization whose safety rules
  /// disable profile analysis included, because it is a safety notice the
  /// itinerary tiles draw as well, in their `itinerary_restrictions` source
  /// layer.
  final core.List<RoadAccessInfo>? road_access_info;

  /// Slope angle segments along the segment geometry in degrees. Each entry
  /// references a coordinate index range. Positive values indicate uphill,
  /// negative values indicate downhill. Null when the metric was never
  /// computed, which is the case for a segment with no geometry or no elevation
  /// data. Never an empty array.
  final core.List<SlopeInfo>? slope_info;

  /// Travel speed in km/h ASKED FOR on level ground: the flat pace the
  /// travel-time model starts from, not the speed actually travelled anywhere
  /// on the segment. Stored rounded to two decimal places, and at most 999.99.
  /// Null when using the activity's default. See speed_info for the speed the
  /// model resolved along the line.
  final core.double? speed;

  /// Resolved travel speed in km/h along the segment geometry. Each entry
  /// references a coordinate index range. This is the per-stretch speed the
  /// duration was integrated over, so summing each stretch's length divided by
  /// its value reproduces duration exactly: it is what the segment actually
  /// travels at there, where speed is only the flat pace it started from. The
  /// model slows a climb, speeds a descent, and charges for a coarse surface or
  /// a technical trail. Null when the metric was never computed, which is the
  /// case for a segment with no geometry or no elevation data. Never an empty
  /// array; `ItineraryPaceSegment.speed_info` is the other way round, and says
  /// why.
  final core.List<SpeedInfo>? speed_info;

  /// Planned start date and time for this segment. Null when not set.
  final core.DateTime? start_at;

  /// Turn-by-turn direction steps along the segment geometry, in travel order.
  /// Carried only by directions-mode segments; null for a linestring segment,
  /// which has no routed maneuvers. Also null on a directions segment whose
  /// geometry was never routed. Never an empty array.
  final core.List<ItineraryDirectionsStep>? steps;

  /// Surface type analysis segments along the segment geometry. Each entry
  /// references a coordinate index range. Null when the metric was never
  /// computed, and also null for a reader not entitled to the terrain analysis:
  /// a request made with a share token, and one made with a publishable key of
  /// an organization whose safety rules disable profile analysis. Never an
  /// empty array.
  final core.List<SurfaceInfo>? surface_info;

  /// Trail difficulty analysis segments along the segment geometry, graded on
  /// the SAC hiking scale for walking activities and the mountain-biking scale
  /// for cycling ones. Each entry references a coordinate index range. Null
  /// when the routing graph carries no trail-difficulty data or the metric was
  /// never computed, and also null for a reader not entitled to the terrain
  /// analysis: a request made with a share token, and one made with a
  /// publishable key of an organization whose safety rules disable profile
  /// analysis. Never an empty array.
  final core.List<TrailDifficultyInfo>? trail_difficulty_info;

  /// Way type analysis segments along the segment geometry. Each entry
  /// references a coordinate index range. Null when the metric was never
  /// computed, and also null for a reader not entitled to the terrain analysis:
  /// a request made with a share token, and one made with a publishable key of
  /// an organization whose safety rules disable profile analysis. Never an
  /// empty array.
  final core.List<WayTypeInfo>? way_type_info;

  /// Reads an `ItinerarySegment` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItinerarySegment fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegment(
      altitude_max: wire.fieldOrNull(map, 'altitude_max', wire.integer),
      altitude_min: wire.fieldOrNull(map, 'altitude_min', wire.integer),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      color: wire.fieldOrNull(map, 'color', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      descent: wire.fieldOrNull(map, 'descent', wire.integer),
      description: wire.fieldOrNull(map, 'description', wire.string),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      geojson: wire.fieldOrNull(map, 'geojson', wire.geometry),
      gradient_max: wire.fieldOrNull(map, 'gradient_max', wire.number),
      gradient_min: wire.fieldOrNull(map, 'gradient_min', wire.number),
      group_id: wire.fieldOrNull(map, 'group_id', wire.string),
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
      name: wire.field(map, 'name', wire.string),
      position: wire.field(map, 'position', wire.integer),
      revision: wire.field(map, 'revision', wire.integer),
      road_access_info: wire.fieldOrNull(
        map,
        'road_access_info',
        wire.listOf(RoadAccessInfo.fromJson),
      ),
      slope_info: wire.fieldOrNull(
        map,
        'slope_info',
        wire.listOf(SlopeInfo.fromJson),
      ),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
      speed_info: wire.fieldOrNull(
        map,
        'speed_info',
        wire.listOf(SpeedInfo.fromJson),
      ),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
      steps: wire.fieldOrNull(
        map,
        'steps',
        wire.listOf(ItineraryDirectionsStep.fromJson),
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
    'altitude_max': altitude_max,
    'altitude_min': altitude_min,
    'ascent': ascent,
    'color': color,
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'descent': descent,
    'description': description,
    'distance': distance,
    'duration': duration,
    'geojson': geojson?.toJson(),
    'gradient_max': gradient_max,
    'gradient_min': gradient_min,
    'group_id': group_id,
    'id': id,
    'itinerary_id': itinerary_id,
    'mode': mode,
    'name': name,
    'position': position,
    'revision': revision,
    'road_access_info': wire.orNull(
      road_access_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'slope_info': wire.orNull(
      slope_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'speed': speed,
    'speed_info': wire.orNull(
      speed_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'start_at': wire.orNull(start_at, wire.writeDateTime),
    'steps': wire.orNull(steps, (v0) => [for (final e0 in v0) e0.toJson()]),
    'surface_info': wire.orNull(
      surface_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'trail_difficulty_info': wire.orNull(
      trail_difficulty_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'way_type_info': wire.orNull(
      way_type_info,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegment &&
          other.altitude_max == altitude_max &&
          other.altitude_min == altitude_min &&
          other.ascent == ascent &&
          other.color == color &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.descent == descent &&
          other.description == description &&
          other.distance == distance &&
          other.duration == duration &&
          other.geojson == geojson &&
          other.gradient_max == gradient_max &&
          other.gradient_min == gradient_min &&
          other.group_id == group_id &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.mode == mode &&
          other.name == name &&
          other.position == position &&
          other.revision == revision &&
          wire.same(other.road_access_info, road_access_info) &&
          wire.same(other.slope_info, slope_info) &&
          other.speed == speed &&
          wire.same(other.speed_info, speed_info) &&
          other.start_at == start_at &&
          wire.same(other.steps, steps) &&
          wire.same(other.surface_info, surface_info) &&
          wire.same(other.trail_difficulty_info, trail_difficulty_info) &&
          wire.same(other.way_type_info, way_type_info));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    altitude_max,
    altitude_min,
    ascent,
    color,
    created_at,
    created_by,
    descent,
    description,
    distance,
    duration,
    geojson,
    gradient_max,
    gradient_min,
    group_id,
    id,
    itinerary_id,
    mode,
    name,
    position,
    revision,
    wire.hashOf(road_access_info),
    wire.hashOf(slope_info),
    speed,
    wire.hashOf(speed_info),
    start_at,
    wire.hashOf(steps),
    wire.hashOf(surface_info),
    wire.hashOf(trail_difficulty_info),
    wire.hashOf(way_type_info),
  ]);
}
