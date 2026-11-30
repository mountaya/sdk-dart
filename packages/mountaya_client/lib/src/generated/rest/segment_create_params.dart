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
import 'segment_mode.dart';

/// Parameters for creating a new segment within an itinerary: appended to the
/// end of its chain, or inserted before the segment `before_segment_id` names.
/// The geometry metrics (distance, duration, elevation, surface, and way type)
/// are computed from the geometry and are not accepted as inputs.
final class SegmentCreateParams {
  /// Creates a `SegmentCreateParams` from the properties it is given.
  const SegmentCreateParams({
    this.before_segment_id,
    this.color,
    this.description,
    required this.geojson,
    required this.mode,
    required this.name,
    this.speed,
    this.start_at,
  });

  /// Identifier of the segment the new one is inserted BEFORE, so the first
  /// segment's identifier inserts at the head of the chain. Optional and not
  /// nullable: omit it to append the new segment to the end of the chain.
  ///
  /// An identifier that names no segment of this itinerary's chain, one of
  /// another itinerary or one already deleted included, is a 400 naming
  /// `before_segment_id` rather than a 404.
  final core.String? before_segment_id;

  /// Hex color code for rendering this segment on the map. Both the three-digit
  /// and the six-digit forms are accepted, in either case, and either is stored
  /// as six lowercase digits (`#F60` and `#FF6600` both as `#ff6600`), which is
  /// the form every read returns.
  ///
  /// Optional and not nullable: omit it to use the default activity color. The
  /// update operation types the same field nullable, because there `null`
  /// returns a segment to that default.
  final core.String? color;

  /// Free-text description of the segment, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit it, or send one that trims to nothing, to create the segment without
  /// one.
  final core.String? description;

  /// The segment's path, as `mode` reads it. In `directions` mode it is a
  /// MultiPoint of 2 to 45 waypoints the route passes through in order, and the
  /// straight line through them must not exceed 100 km; what is stored is the
  /// route computed between them. The MultiPoint is sent bare or inside a
  /// GeometryCollection, the shape a `directions` segment is read in, and only
  /// the collection's MultiPoint is read: a LineString beside it is ignored.
  ///
  /// In `linestring` mode it is the LineString drawn, kept as drawn rather than
  /// routed: the server simplifies it to a 3 m tolerance to remove GPS jitter,
  /// resamples it to about one point every 50 m carrying each point's
  /// elevation, and, when that adds points and the vertices drawn number fewer
  /// than the line's sample budget `ItinerarySegment.geojson` states, stores
  /// those vertices beside it as a MultiPoint in a GeometryCollection. Any
  /// other line, a dense recorded track among them, is stored as the bare
  /// resampled LineString. The LineString is sent bare or inside a
  /// GeometryCollection. When that collection also holds a MultiPoint, the
  /// MultiPoint is read as the vertices drawn: the path is measured, resampled
  /// and analysed from it, and the LineString only has to hold two positions. A
  /// `linestring` segment read with its drawn vertices therefore changes path
  /// through its MultiPoint, or through a bare LineString sent in its place,
  /// never through the LineString beside it.
  ///
  /// Appended to an itinerary that already has segments, the first position is
  /// replaced with the last point of the current last segment, so the new
  /// segment starts where the chain ends, and the 100 km limit is checked after
  /// that replacement. Inserted with `before_segment_id`, the ends are kept
  /// where they were sent: the neighbouring segments move to meet this one. A
  /// `directions` segment is pinned onto every junction it shares with a
  /// neighbour, a short straight connector joining the route to one off the
  /// routable network, so it stays exactly connected to the chain.
  ///
  /// The geometry holds at most 10,000 positions as sent. In `linestring` mode
  /// they are counted across every member of a collection. In `directions` mode
  /// only the MultiPoint read is counted: a LineString beside it, the routed
  /// line a `directions` segment is read with included, is not, whatever its
  /// length, and only the 32 MiB a JSON body may weigh bounds it. A
  /// `linestring` path measures at most 500 km. Either one past its ceiling is
  /// a 400 naming `geojson`.
  ///
  /// Every position is `[longitude, latitude]`, with an optional altitude in
  /// meters. A position `mode` reads (in `linestring` mode every position of
  /// every member, in `directions` mode the MultiPoint's alone) outside the
  /// longitude and latitude ranges is a 400 naming it, and so is one of more
  /// than three numbers when every position carries the same count. The name
  /// runs through the member holding the position: `geojson.coordinates[0]` for
  /// the first position of a bare geometry,
  /// `geojson.geometries[1].coordinates[0]` for the first waypoint of a
  /// `directions` segment sent back as read. A LineString beside a `directions`
  /// MultiPoint is ignored, its positions included. Positions whose counts
  /// differ, and a position of fewer than two numbers, are refused in any
  /// member, that LineString included, as a 400 naming `geojson`.
  final rfc7946.GeoJsonGeometry geojson;

  /// How the segment's path is defined, which decides what `geojson` must
  /// carry: `directions` routes between the waypoints of a MultiPoint,
  /// `linestring` keeps the drawn line rather than routing it.
  final SegmentMode mode;

  /// Display name of the segment, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// Travel speed in km/h used to compute the segment duration. At least 0.01
  /// and at most 999.99, and stored rounded to two decimal places.
  ///
  /// Optional and not nullable: omit it to use the default activity speed. The
  /// update operation types the same field nullable, because there `null`
  /// returns a segment to that default.
  ///
  /// A speed at which the segment would take longer than 99,999,999 seconds, a
  /// long freehand line drawn at a crawl, is a `400` naming `speed`.
  final core.double? speed;

  /// Planned start date and time for this segment.
  ///
  /// Optional and not nullable: omit it to create the segment without one. The
  /// update operation types the same field nullable, because there `null`
  /// clears it.
  final core.DateTime? start_at;

  /// Reads a `SegmentCreateParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SegmentCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return SegmentCreateParams(
      before_segment_id: wire.fieldOrNull(
        map,
        'before_segment_id',
        wire.string,
      ),
      color: wire.fieldOrNull(map, 'color', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      geojson: wire.field(map, 'geojson', wire.geometry),
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
      name: wire.field(map, 'name', wire.string),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'before_segment_id': ?before_segment_id,
    'color': ?color,
    'description': ?description,
    'geojson': geojson.toJson(),
    'mode': mode,
    'name': name,
    'speed': ?speed,
    'start_at': ?wire.orNull(start_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentCreateParams &&
          other.before_segment_id == before_segment_id &&
          other.color == color &&
          other.description == description &&
          other.geojson == geojson &&
          other.mode == mode &&
          other.name == name &&
          other.speed == speed &&
          other.start_at == start_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    before_segment_id,
    color,
    description,
    geojson,
    mode,
    name,
    speed,
    start_at,
  ]);
}
