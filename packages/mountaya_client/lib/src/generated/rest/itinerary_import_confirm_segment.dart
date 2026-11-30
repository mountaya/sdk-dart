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

/// One finalized segment of a confirmed itinerary import: the user-reviewed
/// mode, defining geometry (waypoint MultiPoint for directions, line for
/// linestring), name, and optional color. Metrics are recomputed server-side
/// from the geometry at confirm time and are never accepted as inputs.
final class ItineraryImportConfirmSegment {
  /// Creates an `ItineraryImportConfirmSegment` from the properties it is
  /// given.
  const ItineraryImportConfirmSegment({
    required this.mode,
    required this.geojson,
    required this.name,
    this.color,
    this.speed,
  });

  /// How the segment's path is defined, which decides what `geojson` must
  /// carry: `directions` routes between the waypoints of a MultiPoint,
  /// `linestring` keeps the drawn line rather than routing it.
  final SegmentMode mode;

  /// GeoJSON Geometry defining the segment, as `mode` reads it. For
  /// `directions` it is a MultiPoint of 2 to 45 waypoints the route passes
  /// through in order, and the straight line through them must not exceed 100
  /// km; what is stored is the route computed again at confirm. For
  /// `linestring` it is the LineString drawn, kept as drawn rather than routed:
  /// the server simplifies it to a 3 m tolerance to remove GPS jitter,
  /// resamples it to about one point every 50 m carrying each point's
  /// elevation, and, when that adds points and the vertices drawn number fewer
  /// than the line's sample budget `ItinerarySegment.geojson` states, stores
  /// those vertices beside it as a MultiPoint in a GeometryCollection. Any
  /// other line, a dense recorded track among them, is stored as the bare
  /// resampled LineString. The candidate geometry a preview proposed,
  /// GeometryCollection included, can be sent back unchanged.
  ///
  /// Every segment after the first has its first position replaced with the
  /// last point computed for the segment before it, so the chain is stored
  /// connected whatever gap the reviewed draft held.
  ///
  /// The geometry holds at most 10,000 positions as sent. In `linestring` mode
  /// they are counted across every member of a collection. In `directions` mode
  /// only the MultiPoint read is counted: a LineString beside it, the routed
  /// line of the candidate a preview proposed included, is not, whatever its
  /// length, and only the 32 MiB a JSON body may weigh bounds it. A
  /// `linestring` path measures at most 500 km. Either one past its ceiling is
  /// a 400 naming that segment's `geojson`, `segments[2].geojson` for the
  /// third, before any segment is routed, and nothing is created.
  ///
  /// A position the segment's mode reads (every position of a `linestring`
  /// segment, the MultiPoint's of a `directions` one) outside the longitude and
  /// latitude ranges, or one of more than three numbers, is a 400 naming the
  /// position at fault, for example `segments[0].geojson.coordinates[0]` for
  /// the first position of the first segment sent bare. A draft names at most
  /// 10,000 such faults across its segments, the first in draft order: a
  /// segment reached after them is still held to the position ceiling, and the
  /// rest of its geometry is checked once those faults are fixed. Waypoints the
  /// routing engine cannot route between, in a `directions` segment, are a 400
  /// naming that segment's `geojson`, `segments[1].geojson` for the second, and
  /// nothing is created.
  final rfc7946.GeoJsonGeometry geojson;

  /// Display name of the segment, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// Hex color code for rendering this segment on the map. Both the three-digit
  /// and the six-digit forms are accepted, in either case, and either is stored
  /// as six lowercase digits (`#F60` and `#FF6600` both as `#ff6600`), which is
  /// the form every read returns.
  ///
  /// Optional and not nullable: omit it to use the default activity color.
  final core.String? color;

  /// Travel speed in km/h used to compute the segment duration. At least 0.01
  /// and at most 999.99, and stored rounded to two decimal places.
  ///
  /// Optional and not nullable: omit it to use the default activity speed.
  ///
  /// A speed at which the segment would take longer than 99,999,999 seconds, a
  /// long freehand line drawn at a crawl, is a `400` naming `speed`.
  final core.double? speed;

  /// Reads an `ItineraryImportConfirmSegment` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryImportConfirmSegment fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryImportConfirmSegment(
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
      geojson: wire.field(map, 'geojson', wire.geometry),
      name: wire.field(map, 'name', wire.string),
      color: wire.fieldOrNull(map, 'color', wire.string),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'mode': mode,
    'geojson': geojson.toJson(),
    'name': name,
    'color': ?color,
    'speed': ?speed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryImportConfirmSegment &&
          other.mode == mode &&
          other.geojson == geojson &&
          other.name == name &&
          other.color == color &&
          other.speed == speed);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([mode, geojson, name, color, speed]);
}
