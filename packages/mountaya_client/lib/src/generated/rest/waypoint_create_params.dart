// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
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
import 'waypoint_mode.dart';
import 'waypoint_property.dart';
import 'waypoint_timing.dart';

/// Parameters for creating a new waypoint within an itinerary. `mode`,
/// `position` and `geojson` are always required, and a `poi` requires `name`
/// and `icon` as well; a `point` may carry neither.
///
/// Every optional field is optional and not nullable: omitting it is how a
/// caller says there is none, so an explicit `null` is refused rather than read
/// as a second way of saying the same thing. The update operation is where
/// `null` clears a stored value. Inside `contact`, `media`, `timing` and each
/// entry of `properties`, a member may be `null`, which reads as absent.
final class WaypointCreateParams {
  /// Creates a `WaypointCreateParams` from the properties it is given.
  const WaypointCreateParams({
    this.amenities,
    this.color,
    this.contact,
    this.description,
    required this.geojson,
    this.icon,
    this.media,
    required this.mode,
    this.name,
    required this.position,
    this.properties,
    this.timing,
  });

  /// Services and facilities available at this waypoint. Duplicates are
  /// rejected. Optional and not nullable: omit it for none.
  final core.List<WaypointAmenity>? amenities;

  /// Hex color code for rendering this waypoint on the map. Both the
  /// three-digit and the six-digit forms are accepted, in either case, and
  /// either is stored as six lowercase digits (`#F60` and `#FF6600` both as
  /// `#ff6600`), which is the form every read returns.
  ///
  /// Optional and not nullable: omit it to use the default activity color.
  final core.String? color;

  /// How to reach the place this waypoint marks. An object whose members are
  /// all null or absent is stored as none, and reads back as `null`.
  ///
  /// Optional and not nullable: omit it for none.
  final WaypointContact? contact;

  /// Free-text description of the waypoint, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit it, or send one that trims to nothing, to create the waypoint without
  /// one.
  final core.String? description;

  /// A bare GeoJSON Point representing the waypoint location, the shape a
  /// waypoint's `geojson` is read in. Any other geometry, a GeometryCollection
  /// holding a Point included, is a 400 naming `geojson`. Both modes require
  /// it, so omitting it is a 400. A position outside the longitude and latitude
  /// ranges, or one of more than three numbers, is a 400 naming the position at
  /// fault, for example `geojson[0]`.
  final rfc7946.GeoJsonGeometry geojson;

  /// Icon displayed on the waypoint. Required for a `poi`, which sent without
  /// one is a `400` naming `icon`; optional for a `point`, which shows it when
  /// set. `flag-start` and `flag-end` are refused on every write (400). Not
  /// nullable: omit it for a `point` without one.
  final WaypointIcon? icon;

  /// Photos and external links attached to this waypoint. An object whose
  /// members are all null, absent or empty lists is stored as none, and reads
  /// back as `null`.
  ///
  /// Optional and not nullable: omit it for none.
  final WaypointMedia? media;

  /// Whether the waypoint is a point of interest, which carries a name and an
  /// icon, or a standalone point marker, which may be unnamed.
  final WaypointMode mode;

  /// Display name of the waypoint, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Required when `mode` is `poi`; a `point` may omit it.
  /// A `poi` sent without one is a `400` naming `name`. A name is one line: a
  /// tab, a line break or a line separator between two of its characters is a
  /// `400`, and one at either end is trimmed with the whitespace there.
  final core.String? name;

  /// Zero-based position of the waypoint within its parent itinerary, stored as
  /// given: a waypoint's order is the author's choice, and no other waypoint
  /// moves to make room. Between 0 and 9999.
  final core.int position;

  /// Customer-defined fields for this waypoint, in the order they should be
  /// shown. Keys must be unique within the waypoint. At most 20: the server
  /// enforces the ceiling, and a list over it is a validation error rather than
  /// a truncation.
  ///
  /// Optional and not nullable: omit it for none.
  final core.List<WaypointProperty>? properties;

  /// Cut-off and expected-arrival timing for this waypoint. An object whose
  /// members are all null or absent is stored as none, and reads back as
  /// `null`.
  ///
  /// Optional and not nullable: omit it for none.
  final WaypointTiming? timing;

  /// Reads a `WaypointCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WaypointCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointCreateParams(
      amenities: wire.fieldOrNull(
        map,
        'amenities',
        wire.listOf(WaypointAmenity.fromJson),
      ),
      color: wire.fieldOrNull(map, 'color', wire.string),
      contact: wire.fieldOrNull(map, 'contact', WaypointContact.fromJson),
      description: wire.fieldOrNull(map, 'description', wire.string),
      geojson: wire.field(map, 'geojson', wire.geometry),
      icon: wire.fieldOrNull(map, 'icon', WaypointIcon.fromJson),
      media: wire.fieldOrNull(map, 'media', WaypointMedia.fromJson),
      mode: wire.field(map, 'mode', WaypointMode.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      position: wire.field(map, 'position', wire.integer),
      properties: wire.fieldOrNull(
        map,
        'properties',
        wire.listOf(WaypointProperty.fromJson),
      ),
      timing: wire.fieldOrNull(map, 'timing', WaypointTiming.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'amenities': ?amenities,
    'color': ?color,
    'contact': ?contact?.toJson(),
    'description': ?description,
    'geojson': geojson.toJson(),
    'icon': ?icon,
    'media': ?media?.toJson(),
    'mode': mode,
    'name': ?name,
    'position': position,
    'properties': ?wire.orNull(
      properties,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'timing': ?timing?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointCreateParams &&
          wire.same(other.amenities, amenities) &&
          other.color == color &&
          other.contact == contact &&
          other.description == description &&
          other.geojson == geojson &&
          other.icon == icon &&
          other.media == media &&
          other.mode == mode &&
          other.name == name &&
          other.position == position &&
          wire.same(other.properties, properties) &&
          other.timing == timing);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(amenities),
    color,
    contact,
    description,
    geojson,
    icon,
    media,
    mode,
    name,
    position,
    wire.hashOf(properties),
    timing,
  ]);
}
