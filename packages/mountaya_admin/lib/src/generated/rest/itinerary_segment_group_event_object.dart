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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A segment group as a webhook event carries it: its identifiers, its name and
/// its colour. Which segments it holds is not carried: `getItinerary` reads it.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ItinerarySegmentGroupEventObject implements WebhookEventObject {
  /// Creates an `ItinerarySegmentGroupEventObject` from the properties it is
  /// given.
  const ItinerarySegmentGroupEventObject({
    required this.id,
    required this.itinerary_id,
    required this.name,
    required this.color,
    required this.itinerary_version,
    required this.created_at,
  });

  /// The kind of object this is, always `itinerary.segment_group`: the family
  /// of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `itinerary.segment_group`, the value naming this member of
  /// its union, which the type writes itself.
  core.String get object => 'itinerary.segment_group';

  /// Identifier of the segment group.
  final core.String id;

  /// Identifier of the itinerary the group belongs to.
  final core.String itinerary_id;

  /// The segment group's name.
  final core.String name;

  /// The group's colour, six lowercase hexadecimal digits after `#`.
  final core.String color;

  /// The itinerary's `version` once this change was made, which every change to
  /// its segments, segment groups and waypoints moves. Of two events about one
  /// itinerary, the one carrying the higher figure is the later state.
  final core.int itinerary_version;

  /// When the group was created.
  final core.DateTime created_at;

  /// Reads an `ItinerarySegmentGroupEventObject` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static ItinerarySegmentGroupEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegmentGroupEventObject(
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      color: wire.field(map, 'color', wire.string),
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
    'color': color,
    'itinerary_version': itinerary_version,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegmentGroupEventObject &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.name == name &&
          other.color == color &&
          other.itinerary_version == itinerary_version &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    itinerary_id,
    name,
    color,
    itinerary_version,
    created_at,
  ]);
}
