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

/// Parameters for updating an existing segment. Only provided fields are
/// updated. The geometry metrics (distance, duration, elevation, surface, and
/// way type) are computed server-side from the geometry and are not accepted as
/// inputs.
///
/// The segment's mode is not settable here: changing which engine defines a
/// segment re-derives its geometry and can fail routing, so it has its own
/// operation (postItinerarySegmentConvert) with its own failure semantics.
final class SegmentUpdateParams {
  /// Creates a `SegmentUpdateParams` from the properties it is given.
  ///
  /// `color`, `description`, `speed` and `start_at` are setters, assigned in a
  /// cascade after the type is built.
  SegmentUpdateParams({this.geojson, this.name});

  /// Hex color code for rendering this segment on the map. Both the three-digit
  /// and the six-digit forms are accepted, in either case, and either is stored
  /// as six lowercase digits (`#F60` and `#FF6600` both as `#ff6600`), which is
  /// the form every read returns. Omit to keep the current value; `null`
  /// returns the segment to the default activity color.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get color => _color?.value;

  /// Assigns `color`, `null` included, which is then sent.
  set color(core.String? value) => _color = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _color;

  /// Free-text description of the segment, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit to keep the current value; `null`, or a value that trims to nothing,
  /// clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get description => _description?.value;

  /// Assigns `description`, `null` included, which is then sent.
  set description(core.String? value) =>
      _description = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _description;

  /// GeoJSON Geometry representing the segment path, read as the segment's mode
  /// reads it on creation. In directions mode it is a MultiPoint of 2 to 45
  /// waypoints (inclusive), sent bare or inside a GeometryCollection whose
  /// MultiPoint alone is read, and the straight line through them must not
  /// exceed 100 km. In linestring mode it is a LineString, sent bare or inside
  /// a GeometryCollection, kept as drawn rather than routed and simplified and
  /// resampled as it is on creation. When that collection also holds a
  /// MultiPoint, the MultiPoint is read as the vertices drawn and the
  /// LineString only has to hold two positions, so a segment read with its
  /// drawn vertices changes path through its MultiPoint, or through a bare
  /// LineString sent in its place. Either way the segment's `geojson` as read
  /// is accepted back unchanged.
  ///
  /// The geometry holds at most 10,000 positions as sent. In linestring mode
  /// they are counted across every member of a collection. In directions mode
  /// only the MultiPoint read is counted: the routed LineString a directions
  /// segment is read with is not, whatever its length, so it is accepted back
  /// beside its MultiPoint, bounded only by the 32 MiB a JSON body may weigh. A
  /// linestring path measures at most 500 km. Either one past its ceiling is a
  /// 400 naming `geojson`.
  ///
  /// A position the segment's mode reads (in linestring mode every position of
  /// every member, in directions mode the MultiPoint's alone) outside the
  /// longitude and latitude ranges is a 400 naming it, and so is one of more
  /// than three numbers when every position carries the same count. The name
  /// runs through the member holding the position: `geojson.coordinates[0]` for
  /// the first position of a bare geometry,
  /// `geojson.geometries[1].coordinates[0]` for the first waypoint of a
  /// directions segment sent back as read. The routed LineString beside a
  /// directions MultiPoint is ignored, its positions included. Positions whose
  /// counts differ, and a position of fewer than two numbers, are refused in
  /// any member, that LineString included, as a 400 naming `geojson`.
  ///
  /// Optional and not nullable, unlike every other field on this operation:
  /// omit it to leave the stored geometry untouched. There is no way to clear a
  /// segment's geometry through this operation, because a segment without
  /// geometry cannot be routed or measured, so a `null` is a 400.
  final rfc7946.GeoJsonGeometry? geojson;

  /// Display name of the segment. Omit to keep the current value. 2 to 30
  /// characters as sent; leading and trailing whitespace is then trimmed, and
  /// what remains must still be at least 2 characters. A name is one line: a
  /// tab, a line break or a line separator between two of its characters is a
  /// `400`, and one at either end is trimmed with the whitespace there.
  final core.String? name;

  /// Travel speed in km/h used to compute the segment duration. Omit to keep
  /// the current value; `null` returns the segment to the default activity
  /// speed. At least 0.01 and at most 999.99, and stored rounded to two decimal
  /// places.
  ///
  /// A speed at which the segment would take longer than 99,999,999 seconds, a
  /// long freehand line drawn at a crawl, is a `400` naming `speed`.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.double? get speed => _speed?.value;

  /// Assigns `speed`, `null` included, which is then sent.
  set speed(core.double? value) => _speed = wire.Assigned<core.double?>(value);

  wire.Assigned<core.double?>? _speed;

  /// Planned start date and time for this segment. Omit to keep the current
  /// value; `null` clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.DateTime? get start_at => _start_at?.value;

  /// Assigns `start_at`, `null` included, which is then sent.
  set start_at(core.DateTime? value) =>
      _start_at = wire.Assigned<core.DateTime?>(value);

  wire.Assigned<core.DateTime?>? _start_at;

  /// Reads a `SegmentUpdateParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SegmentUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = SegmentUpdateParams(
      geojson: wire.fieldOrNull(map, 'geojson', wire.geometry),
      name: wire.fieldOrNull(map, 'name', wire.string),
    );
    if (map.containsKey('color')) {
      result.color = wire.fieldOrNull(map, 'color', wire.string);
    }
    if (map.containsKey('description')) {
      result.description = wire.fieldOrNull(map, 'description', wire.string);
    }
    if (map.containsKey('speed')) {
      result.speed = wire.fieldOrNull(map, 'speed', wire.number);
    }
    if (map.containsKey('start_at')) {
      result.start_at = wire.fieldOrNull(map, 'start_at', wire.dateTime);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_color case final assigned?) 'color': assigned.value,
    if (_description case final assigned?) 'description': assigned.value,
    'geojson': ?geojson?.toJson(),
    'name': ?name,
    if (_speed case final assigned?) 'speed': assigned.value,
    if (_start_at case final assigned?)
      'start_at': wire.orNull(assigned.value, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentUpdateParams &&
          other._color == _color &&
          other._description == _description &&
          other.geojson == geojson &&
          other.name == name &&
          other._speed == _speed &&
          other._start_at == _start_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    _color,
    _description,
    geojson,
    name,
    _speed,
    _start_at,
  ]);
}
