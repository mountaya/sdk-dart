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
import 'collab_change_action.dart';
import 'collab_change_kind.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame reporting that an itinerary was created, updated, or deleted.
/// It names what changed, never how, so a consumer refetches the itinerary
/// rather than patching its copy from the frame.
///
/// A create reaches only the watching organization's list stream, because
/// nobody has the new itinerary open yet; an update or a delete reaches both
/// that stream and the itinerary's own editor stream.
///
/// A write that reshapes the itinerary's chain or its groups is reported as an
/// update of the itinerary rather than of a segment: deleting, merging,
/// splitting or converting a segment, inserting one before another, and
/// creating, changing or dissolving a segment group. So is a publication made
/// or withdrawn.
final class CollabItineraryChangedEvent implements CollabStreamEvent {
  /// Creates a `CollabItineraryChangedEvent` from the properties it is given.
  const CollabItineraryChangedEvent({
    required this.kind,
    required this.action,
    required this.id,
    required this.itinerary_id,
    required this.organization_id,
    required this.revision,
    required this.actor_id,
    required this.occurred_at,
  });

  /// Always `itinerary.changed` on this frame, and the value of the record's
  /// `event:` field. Branch on it to route the frame; the enum carries every
  /// type the three collaboration streams publish, not only this one.
  ///
  /// It is always `itinerary.changed`, the value naming this member of its
  /// union, which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.itineraryChanged;

  /// Always `itinerary` on this frame. It restates the family already encoded
  /// in `type`, so a consumer holding only the decoded payload never has to
  /// split the type string to learn what changed.
  final CollabChangeKind kind;

  /// Which mutation happened to the itinerary. This is the field that varies on
  /// this frame: refetch on a create or an update, drop the local copy on a
  /// delete.
  final CollabChangeAction action;

  /// Identifier of the itinerary that changed.
  final core.String id;

  /// The same itinerary as `id`. Every change frame carries the itinerary it
  /// belongs to in one field whatever its family, and here the itinerary is the
  /// subject itself.
  final core.String itinerary_id;

  /// Identifier of the organization that owns the itinerary. Always present: a
  /// change to a personal itinerary, made from an individual account and owned
  /// by no organization, is not broadcast, so no event carries one.
  final core.String organization_id;

  /// The itinerary's revision after the change, for a consumer holding an older
  /// copy. It is 0 on a delete, where no revision is read: a delete is terminal
  /// for the resource, so the value is never something to compare against. It
  /// is 0 on an update as well when the write was made but the itinerary could
  /// not be read back after it, so the request that made it was answered with a
  /// failure: the change is announced whatever its request was answered. On an
  /// update carrying 0, refetch the itinerary, and never skip a frame because
  /// its revision is not above the one your copy holds.
  final core.int revision;

  /// Identifier of the member whose action produced the change.
  final core.String actor_id;

  /// When the change occurred, as the server recorded it. A client that
  /// receives events out of order sorts on this rather than on arrival.
  final core.DateTime occurred_at;

  /// Reads a `CollabItineraryChangedEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabItineraryChangedEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabItineraryChangedEvent(
      kind: wire.field(map, 'kind', CollabChangeKind.fromJson),
      action: wire.field(map, 'action', CollabChangeAction.fromJson),
      id: wire.field(map, 'id', wire.string),
      itinerary_id: wire.field(map, 'itinerary_id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      revision: wire.field(map, 'revision', wire.integer),
      actor_id: wire.field(map, 'actor_id', wire.string),
      occurred_at: wire.field(map, 'occurred_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'kind': kind,
    'action': action,
    'id': id,
    'itinerary_id': itinerary_id,
    'organization_id': organization_id,
    'revision': revision,
    'actor_id': actor_id,
    'occurred_at': wire.writeDateTime(occurred_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabItineraryChangedEvent &&
          other.kind == kind &&
          other.action == action &&
          other.id == id &&
          other.itinerary_id == itinerary_id &&
          other.organization_id == organization_id &&
          other.revision == revision &&
          other.actor_id == actor_id &&
          other.occurred_at == occurred_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    kind,
    action,
    id,
    itinerary_id,
    organization_id,
    revision,
    actor_id,
    occurred_at,
  ]);
}
