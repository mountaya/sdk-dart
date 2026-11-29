// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/waypoint_mode.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A waypoint as a webhook event carries it: its identifiers, its name and its
/// mode. Its location and content are never carried: `getItinerary` reads them.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ItineraryWaypointEventObject implements WebhookEventObject {
  /// Creates an `ItineraryWaypointEventObject` from the properties it is given.
  const ItineraryWaypointEventObject({
    required this.id,
    required this.itinerary_id,
    required this.name,
    required this.mode,
    required this.itinerary_version,
    required this.created_at,
  });

  /// The kind of object this is, always `itinerary.waypoint`: the family of the
  /// event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `itinerary.waypoint`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'itinerary.waypoint';

  /// Identifier of the waypoint.
  final core.String id;

  /// Identifier of the itinerary the waypoint belongs to.
  final core.String itinerary_id;

  /// The waypoint's name, null on one that carries none.
  final core.String? name;

  /// What kind of waypoint it is.
  final WaypointMode mode;

  /// The itinerary's `version` once this change was made, which every change to
  /// its segments, segment groups and waypoints moves. Of two events about one
  /// itinerary, the one carrying the higher figure is the later state.
  final core.int itinerary_version;

  /// When the waypoint was created.
  final core.DateTime created_at;

  /// Reads an `ItineraryWaypointEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryWaypointEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryWaypointEventObject(
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      mode: wire.field(map, 'mode', WaypointMode.fromJson),
      itinerary_version: wire.field(map, 'itinerary_version', wire.integer),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'itinerary_id': itinerary_id,
    'name': name,
    'mode': mode,
    'itinerary_version': itinerary_version,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryWaypointEventObject &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.name == name &&
          other.mode == mode &&
          other.itinerary_version == itinerary_version &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    itinerary_id,
    name,
    mode,
    itinerary_version,
    created_at,
  ]);
}
