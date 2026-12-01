// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/itinerary_status.dart';
import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'itinerary_origin.dart';
import 'webhook_event_object.dart';

/// An itinerary as a webhook event carries it: its identifiers, its name and
/// description, its status, whether it is private, and its version. Its
/// segments, waypoints and geometry are never carried: `getItinerary` reads
/// them.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ItineraryEventObject implements WebhookEventObject {
  /// Creates an `ItineraryEventObject` from the properties it is given.
  const ItineraryEventObject({
    required this.id,
    required this.organization_id,
    required this.activity_id,
    required this.name,
    required this.description,
    required this.status,
    required this.is_private,
    required this.version,
    this.origin,
    required this.created_by,
    required this.created_at,
    required this.updated_at,
  });

  /// The kind of object this is, always `itinerary`: the family of the event
  /// types that carry it, and what tells the members of `WebhookEventObject`
  /// apart.
  ///
  /// It is always `itinerary`, the value naming this member of its union, which
  /// the type writes itself.
  core.String get object => 'itinerary';

  /// Identifier of the itinerary.
  final core.String id;

  /// Identifier of the organization the itinerary belongs to.
  final core.String organization_id;

  /// Identifier of the itinerary's activity, in the catalog `getActivities`
  /// lists.
  final core.String activity_id;

  /// The itinerary's name.
  final core.String name;

  /// The itinerary's description, null when it has none.
  final core.String? description;

  /// Whether the itinerary has a live publication once this change was made.
  final ItineraryStatus status;

  /// Whether the itinerary is private to the organization.
  final core.bool is_private;

  /// The itinerary's version once this change was made. It climbs with every
  /// change a read of the itinerary shows, so of two events about one itinerary
  /// the one carrying the higher `version` is the later state: events are not
  /// delivered in order. A delete is the itinerary's last version change:
  /// `itinerary.deleted` carries the version one past the last the itinerary
  /// held, so an event about it that arrives after its delete is never the
  /// later state.
  final core.int version;

  /// How the itinerary came to be. Present on `itinerary.created` alone.
  final ItineraryOrigin? origin;

  /// The user who created the itinerary.
  final RelationToUser created_by;

  /// When the itinerary was created.
  final core.DateTime created_at;

  /// When the itinerary last changed.
  final core.DateTime updated_at;

  /// Reads an `ItineraryEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      activity_id: wire.field(map, 'activity_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      status: wire.field(map, 'status', ItineraryStatus.fromJson),
      is_private: wire.field(map, 'is_private', wire.boolean),
      version: wire.field(map, 'version', wire.integer),
      origin: wire.fieldOrNull(map, 'origin', ItineraryOrigin.fromJson),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'activity_id': activity_id,
    'name': name,
    'description': description,
    'status': status,
    'is_private': is_private,
    'version': version,
    'origin': ?origin,
    'created_by': created_by.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.activity_id == activity_id &&
          other.name == name &&
          other.description == description &&
          other.status == status &&
          other.is_private == is_private &&
          other.version == version &&
          other.origin == origin &&
          other.created_by == created_by &&
          other.created_at == created_at &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    activity_id,
    name,
    description,
    status,
    is_private,
    version,
    origin,
    created_by,
    created_at,
    updated_at,
  ]);
}
