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
import 'relation_to_user.dart';
import 'waypoint_amenity.dart';
import 'waypoint_contact.dart';
import 'waypoint_icon.dart';
import 'waypoint_media.dart';
import 'waypoint_mode.dart';
import 'waypoint_property.dart';
import 'waypoint_timing.dart';

/// A standalone waypoint on an itinerary: a point of interest or a point marker
/// with an optional name, icon, color, and a Point location.
///
/// Beyond that marker, a waypoint describes the place it sits on: what is
/// available there (`amenities`), when it opens and closes (`timing`), how to
/// reach it (`contact`), what it looks like (`media`), and whatever else the
/// author needs to publish about it (`properties`).
///
/// Altitude and distance along the route are deliberately absent. Both are
/// derived from the itinerary's geometry when the waypoint is projected onto
/// it, and storing them here would create a second answer that drifts from the
/// first.
final class ItineraryWaypoint {
  /// Creates an `ItineraryWaypoint` from the properties it is given.
  const ItineraryWaypoint({
    required this.amenities,
    required this.color,
    required this.contact,
    required this.created_at,
    required this.created_by,
    required this.description,
    required this.geojson,
    required this.icon,
    required this.id,
    required this.itinerary_id,
    required this.media,
    required this.mode,
    required this.name,
    required this.position,
    required this.properties,
    required this.revision,
    required this.timing,
  });

  /// Services and facilities available at this waypoint, in no particular order
  /// and without duplicates. Empty when none are declared, never null, so a
  /// reader can iterate it unconditionally.
  final core.List<WaypointAmenity> amenities;

  /// Hex color code for rendering this waypoint on the map. Always the
  /// six-digit lowercase form, whichever form was written. Null when using the
  /// default activity color.
  final core.String? color;

  /// How to reach the place this waypoint marks. Null when no contact details
  /// are provided, including when every member of the object written was null
  /// or absent.
  final WaypointContact? contact;

  /// Timestamp of the waypoint's creation.
  final core.DateTime created_at;

  /// The user who created the waypoint. It is the author rather than the last
  /// editor, and it does not move when another member edits the waypoint.
  final RelationToUser created_by;

  /// Free-text description of the waypoint. Null when it has none.
  final core.String? description;

  /// The waypoint's location, a bare GeoJSON Point, never a collection holding
  /// one: the shape every waypoint write takes, so a location read can be sent
  /// back as it is. Null when the waypoint has no location yet.
  final rfc7946.GeoJsonGeometry? geojson;

  /// Icon for the waypoint. A `poi` always carries one; a `point` carries one
  /// when it was given one. Null when not provided.
  final WaypointIcon? icon;

  /// Unique identifier of the waypoint.
  final core.String id;

  /// Identifier of the parent itinerary.
  final core.String itinerary_id;

  /// Photos and external links attached to this waypoint. Null when none are
  /// attached, including when every member of the object written was null,
  /// absent or an empty list.
  final WaypointMedia? media;

  /// Whether the waypoint is a point of interest, which carries a name and an
  /// icon, or a standalone point marker, which may be unnamed.
  final WaypointMode mode;

  /// Display name of the waypoint. Null only for a `point`, which may be
  /// unnamed; a `poi` always carries one.
  final core.String? name;

  /// Zero-based position of the waypoint within its parent itinerary. Set by
  /// the caller, unlike a segment's: a waypoint is a standalone marker whose
  /// order is the author's choice, where a segment's position is derived from
  /// the chain it sits in and is `readOnly` for that reason. Creating a
  /// waypoint requires one and an update may move it.
  final core.int position;

  /// Customer-defined fields for this waypoint, in the order they should be
  /// shown. Keys are unique within a waypoint. Null when none are defined.
  /// Never an empty array. At most 20: the server enforces the ceiling, and a
  /// list over it is a validation error rather than a truncation.
  final core.List<WaypointProperty>? properties;

  /// Revision number of the waypoint, incremented on each change. A consumer
  /// holding an older copy compares it with the `revision` a change frame
  /// carries; no request takes it.
  final core.int revision;

  /// Cut-off and expected-arrival timing published for this waypoint. Null when
  /// the waypoint carries no timing, including when every member of the object
  /// written was null or absent.
  final WaypointTiming? timing;

  /// Reads an `ItineraryWaypoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryWaypoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryWaypoint(
      amenities: wire.field(
        map,
        'amenities',
        wire.listOf(WaypointAmenity.fromJson),
      ),
      color: wire.fieldOrNull(map, 'color', wire.string),
      contact: wire.fieldOrNull(map, 'contact', WaypointContact.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      description: wire.fieldOrNull(map, 'description', wire.string),
      geojson: wire.fieldOrNull(map, 'geojson', wire.geometry),
      icon: wire.fieldOrNull(map, 'icon', WaypointIcon.fromJson),
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      media: wire.fieldOrNull(map, 'media', WaypointMedia.fromJson),
      mode: wire.field(map, 'mode', WaypointMode.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      position: wire.field(map, 'position', wire.integer),
      properties: wire.fieldOrNull(
        map,
        'properties',
        wire.listOf(WaypointProperty.fromJson),
      ),
      revision: wire.field(map, 'revision', wire.integer),
      timing: wire.fieldOrNull(map, 'timing', WaypointTiming.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'amenities': amenities,
    'color': color,
    'contact': contact?.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'description': description,
    'geojson': geojson?.toJson(),
    'icon': icon,
    'id': id,
    'itinerary_id': itinerary_id,
    'media': media?.toJson(),
    'mode': mode,
    'name': name,
    'position': position,
    'properties': wire.orNull(
      properties,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'revision': revision,
    'timing': timing?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryWaypoint &&
          wire.same(other.amenities, amenities) &&
          other.color == color &&
          other.contact == contact &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.description == description &&
          other.geojson == geojson &&
          other.icon == icon &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.media == media &&
          other.mode == mode &&
          other.name == name &&
          other.position == position &&
          wire.same(other.properties, properties) &&
          other.revision == revision &&
          other.timing == timing);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(amenities),
    color,
    contact,
    created_at,
    created_by,
    description,
    geojson,
    icon,
    id,
    itinerary_id,
    media,
    mode,
    name,
    position,
    wire.hashOf(properties),
    revision,
    timing,
  ]);
}
