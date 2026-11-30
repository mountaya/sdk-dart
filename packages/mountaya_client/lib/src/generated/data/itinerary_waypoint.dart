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

import '../wire.dart' as wire;
import 'waypoint_amenity.dart';
import 'waypoint_contact.dart';
import 'waypoint_media.dart';
import 'waypoint_property.dart';
import 'waypoint_timing.dart';

/// One waypoint of an itinerary: a single point along it.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ItineraryWaypoint {
  /// Creates an `ItineraryWaypoint` from the properties it is given.
  const ItineraryWaypoint({
    this.id,
    this.name,
    this.description,
    this.position,
    this.point,
    this.amenities,
    this.timing,
    this.contact,
    this.media,
    this.properties,
  });

  /// Waypoint identifier.
  final core.String? id;

  /// Display name of the waypoint. Null only for a POINT, a standalone marker,
  /// which may be unnamed; a POI, a point of interest, always carries one.
  final core.String? name;

  /// Free-text description of the waypoint. Null when it has none.
  final core.String? description;

  /// Zero-based position of the waypoint within the itinerary's ordered chain.
  final core.int? position;

  /// Waypoint location as [longitude, latitude] (WGS 84); null when the
  /// waypoint has no geometry.
  final core.List<core.double>? point;

  /// Services and facilities available at this waypoint, in no particular order
  /// and without duplicates. Empty when none are declared, never null, so it
  /// can be iterated unconditionally.
  final core.List<WaypointAmenity>? amenities;

  /// Cut-off and planned stop; null when the waypoint carries no timing.
  final WaypointTiming? timing;

  /// How to reach the place this waypoint marks; null when the waypoint carries
  /// no contact detail.
  final WaypointContact? contact;

  /// Photos and external links; null when none are attached, so a non-null
  /// value carries at least one of the two lists.
  final WaypointMedia? media;

  /// Customer-defined fields, in the order they should be shown. Keys are
  /// unique within a waypoint. Null when the waypoint defines none. The empty
  /// case is carried as null rather than as an empty list, so check for null
  /// before iterating.
  final core.List<WaypointProperty>? properties;

  /// Reads an `ItineraryWaypoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryWaypoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryWaypoint(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      position: wire.fieldOrNull(map, 'position', wire.integer),
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      amenities: wire.fieldOrNull(
        map,
        'amenities',
        wire.listOf(WaypointAmenity.fromJson),
      ),
      timing: wire.fieldOrNull(map, 'timing', WaypointTiming.fromJson),
      contact: wire.fieldOrNull(map, 'contact', WaypointContact.fromJson),
      media: wire.fieldOrNull(map, 'media', WaypointMedia.fromJson),
      properties: wire.fieldOrNull(
        map,
        'properties',
        wire.listOf(WaypointProperty.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'description': ?description,
    'position': ?position,
    'point': ?point,
    'amenities': ?amenities,
    'timing': ?timing?.toJson(),
    'contact': ?contact?.toJson(),
    'media': ?media?.toJson(),
    'properties': ?wire.orNull(
      properties,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryWaypoint &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.position == position &&
          wire.same(other.point, point) &&
          wire.same(other.amenities, amenities) &&
          other.timing == timing &&
          other.contact == contact &&
          other.media == media &&
          wire.same(other.properties, properties));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    name,
    description,
    position,
    wire.hashOf(point),
    wire.hashOf(amenities),
    timing,
    contact,
    media,
    wire.hashOf(properties),
  ]);
}
