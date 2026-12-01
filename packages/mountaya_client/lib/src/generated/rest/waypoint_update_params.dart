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
import 'waypoint_amenity.dart';
import 'waypoint_contact.dart';
import 'waypoint_icon.dart';
import 'waypoint_media.dart';
import 'waypoint_property.dart';
import 'waypoint_timing.dart';

/// Parameters for updating an existing waypoint. Only provided fields are
/// updated.
final class WaypointUpdateParams {
  /// Creates a `WaypointUpdateParams` from the properties it is given.
  ///
  /// `amenities`, `color`, `contact`, `description`, `media`, `name`,
  /// `properties` and `timing` are setters, assigned in a cascade after the
  /// type is built.
  WaypointUpdateParams({this.geojson, this.icon, this.position});

  /// Services and facilities available at this waypoint. Replaces the stored
  /// list wholesale rather than merging into it. Duplicates are rejected. Omit
  /// it to keep the current list; `null` or an empty array clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.List<WaypointAmenity>? get amenities => _amenities?.value;

  /// Assigns `amenities`, `null` included, which is then sent.
  set amenities(core.List<WaypointAmenity>? value) =>
      _amenities = wire.Assigned<core.List<WaypointAmenity>?>(value);

  wire.Assigned<core.List<WaypointAmenity>?>? _amenities;

  /// Hex color code for rendering this waypoint on the map. Both the
  /// three-digit and the six-digit forms are accepted, in either case, and
  /// either is stored as six lowercase digits (`#F60` and `#FF6600` both as
  /// `#ff6600`), which is the form every read returns. Omit it to keep the
  /// current value; `null` returns the waypoint to the default activity color.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get color => _color?.value;

  /// Assigns `color`, `null` included, which is then sent.
  set color(core.String? value) => _color = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _color;

  /// How to reach the place this waypoint marks. Replaces the stored object
  /// wholesale rather than merging into it. Omit it to keep the current value;
  /// `null`, or an object whose members are all null or absent, clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  WaypointContact? get contact => _contact?.value;

  /// Assigns `contact`, `null` included, which is then sent.
  set contact(WaypointContact? value) =>
      _contact = wire.Assigned<WaypointContact?>(value);

  wire.Assigned<WaypointContact?>? _contact;

  /// Free-text description of the waypoint, at most 100 characters as sent,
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

  /// A bare GeoJSON Point representing the waypoint location, the shape a
  /// waypoint's `geojson` is read in, so a location read can be sent back as it
  /// is. Any other geometry, a GeometryCollection holding a Point included, is
  /// a 400 naming `geojson`. Optional and not nullable: omit it to leave the
  /// stored location untouched; a `null` is a 400. A position outside the
  /// longitude and latitude ranges, or one of more than three numbers, is a 400
  /// naming the position at fault, for example `geojson[0]`.
  final rfc7946.GeoJsonGeometry? geojson;

  /// Icon displayed on the waypoint. Required for a `poi`; optional for a
  /// `point`, which shows it when set. `flag-start` and `flag-end` are refused
  /// on every write (400). Optional and not nullable: omit it to leave the
  /// stored icon untouched. Unlike `name`, `description` and `color`, which are
  /// nullable here, an icon cannot be cleared through this operation.
  final WaypointIcon? icon;

  /// Photos and external links attached to this waypoint. Replaces the stored
  /// object wholesale rather than merging into it. Omit it to keep the current
  /// value; `null`, or an object whose members are all null, absent or empty
  /// lists, clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  WaypointMedia? get media => _media?.value;

  /// Assigns `media`, `null` included, which is then sent.
  set media(WaypointMedia? value) =>
      _media = wire.Assigned<WaypointMedia?>(value);

  wire.Assigned<WaypointMedia?>? _media;

  /// Display name of the waypoint, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Omit to keep the current value; `null` clears it. A
  /// `poi` requires a name, so clearing a `poi`'s name is a `400` naming
  /// `name`; a `point` may be unnamed. A name is one line: a tab, a line break
  /// or a line separator between two of its characters is a `400`, and one at
  /// either end is trimmed with the whitespace there.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get name => _name?.value;

  /// Assigns `name`, `null` included, which is then sent.
  set name(core.String? value) => _name = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _name;

  /// Zero-based position of the waypoint within its parent itinerary, stored as
  /// given: no other waypoint moves to make room. Optional and not nullable:
  /// omit it to keep the current position. Between 0 and 9999.
  final core.int? position;

  /// Customer-defined fields for this waypoint. Replaces the stored list
  /// wholesale rather than merging into it. Keys must be unique within the
  /// waypoint. Omit it to keep the current list; `null` or an empty array
  /// clears it. At most 20: the server enforces the ceiling, and a list over it
  /// is a validation error rather than a truncation.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.List<WaypointProperty>? get properties => _properties?.value;

  /// Assigns `properties`, `null` included, which is then sent.
  set properties(core.List<WaypointProperty>? value) =>
      _properties = wire.Assigned<core.List<WaypointProperty>?>(value);

  wire.Assigned<core.List<WaypointProperty>?>? _properties;

  /// Cut-off and expected-arrival timing for this waypoint. Replaces the stored
  /// object wholesale rather than merging into it. Omit it to keep the current
  /// value; `null`, or an object whose members are all null or absent, clears
  /// it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  WaypointTiming? get timing => _timing?.value;

  /// Assigns `timing`, `null` included, which is then sent.
  set timing(WaypointTiming? value) =>
      _timing = wire.Assigned<WaypointTiming?>(value);

  wire.Assigned<WaypointTiming?>? _timing;

  /// Reads a `WaypointUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WaypointUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointUpdateParams(
      geojson: wire.fieldOrNull(map, 'geojson', wire.geometry),
      icon: wire.fieldOrNull(map, 'icon', WaypointIcon.fromJson),
      position: wire.fieldOrNull(map, 'position', wire.integer),
    );
    if (map.containsKey('amenities')) {
      result.amenities = wire.fieldOrNull(
        map,
        'amenities',
        wire.listOf(WaypointAmenity.fromJson),
      );
    }
    if (map.containsKey('color')) {
      result.color = wire.fieldOrNull(map, 'color', wire.string);
    }
    if (map.containsKey('contact')) {
      result.contact = wire.fieldOrNull(
        map,
        'contact',
        WaypointContact.fromJson,
      );
    }
    if (map.containsKey('description')) {
      result.description = wire.fieldOrNull(map, 'description', wire.string);
    }
    if (map.containsKey('media')) {
      result.media = wire.fieldOrNull(map, 'media', WaypointMedia.fromJson);
    }
    if (map.containsKey('name')) {
      result.name = wire.fieldOrNull(map, 'name', wire.string);
    }
    if (map.containsKey('properties')) {
      result.properties = wire.fieldOrNull(
        map,
        'properties',
        wire.listOf(WaypointProperty.fromJson),
      );
    }
    if (map.containsKey('timing')) {
      result.timing = wire.fieldOrNull(map, 'timing', WaypointTiming.fromJson);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_amenities case final assigned?) 'amenities': assigned.value,
    if (_color case final assigned?) 'color': assigned.value,
    if (_contact case final assigned?) 'contact': assigned.value?.toJson(),
    if (_description case final assigned?) 'description': assigned.value,
    'geojson': ?geojson?.toJson(),
    'icon': ?icon,
    if (_media case final assigned?) 'media': assigned.value?.toJson(),
    if (_name case final assigned?) 'name': assigned.value,
    'position': ?position,
    if (_properties case final assigned?)
      'properties': wire.orNull(
        assigned.value,
        (v0) => [for (final e0 in v0) e0.toJson()],
      ),
    if (_timing case final assigned?) 'timing': assigned.value?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointUpdateParams &&
          other._amenities == _amenities &&
          other._color == _color &&
          other._contact == _contact &&
          other._description == _description &&
          other.geojson == geojson &&
          other.icon == icon &&
          other._media == _media &&
          other._name == _name &&
          other.position == position &&
          other._properties == _properties &&
          other._timing == _timing);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    _amenities,
    _color,
    _contact,
    _description,
    geojson,
    icon,
    _media,
    _name,
    position,
    _properties,
    _timing,
  ]);
}
