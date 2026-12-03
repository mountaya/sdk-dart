// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/segment_mode.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A segment as a webhook event carries it: its identifiers, its name and how
/// it is drawn. Its geometry and figures are never carried, and neither is its
/// place in the chain: an insert, a removal at the head, a merge or a split
/// renumbers the segments after it, which record no event of their own.
/// `getItinerary` reads the whole chain.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class ItinerarySegmentEventObject implements WebhookEventObject {
  /// Creates an `ItinerarySegmentEventObject` from the properties it is given.
  const ItinerarySegmentEventObject({
    required this.id,
    required this.itinerary_id,
    required this.name,
    required this.mode,
    required this.itinerary_version,
    required this.created_at,
  });

  /// The kind of object this is, always `itinerary.segment`: the family of the
  /// event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `itinerary.segment`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'itinerary.segment';

  /// Identifier of the segment.
  final core.String id;

  /// Identifier of the itinerary the segment belongs to.
  final core.String itinerary_id;

  /// The segment's name.
  final core.String name;

  /// How the segment is drawn once this change was made.
  final SegmentMode mode;

  /// The itinerary's `version` once this change was made, which every change to
  /// its segments, segment groups and waypoints moves. Of two events about one
  /// itinerary, the one carrying the higher figure is the later state.
  final core.int itinerary_version;

  /// When the segment was created.
  final core.DateTime created_at;

  /// Reads an `ItinerarySegmentEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItinerarySegmentEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySegmentEventObject(
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      mode: wire.field(map, 'mode', SegmentMode.fromJson),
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
      (other is ItinerarySegmentEventObject &&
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
