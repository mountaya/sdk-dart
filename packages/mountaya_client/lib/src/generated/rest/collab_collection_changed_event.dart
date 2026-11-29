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

import '../wire.dart' as wire;
import 'collab_change_action.dart';
import 'collab_change_kind.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame reporting that a collection was created, updated, or deleted,
/// or that an itinerary or a zone entered or left one. It names what changed,
/// never how, so a consumer refetches the collection rather than patching its
/// copy from the frame.
///
/// It reaches only the watching organization's list stream, for every action: a
/// collection is a folder, with no editing session and no stream of its own, so
/// everything about it (its name, its privacy, what it holds, whether it still
/// exists) is a list concern.
final class CollabCollectionChangedEvent implements CollabStreamEvent {
  /// Creates a `CollabCollectionChangedEvent` from the properties it is given.
  const CollabCollectionChangedEvent({
    required this.kind,
    required this.action,
    required this.id,
    required this.itinerary_id,
    required this.organization_id,
    required this.revision,
    required this.actor_id,
    required this.occurred_at,
  });

  /// Always `collection.changed` on this frame, and the value of the record's
  /// `event:` field. Branch on it to route the frame; the enum carries every
  /// type the three collaboration streams publish, not only this one.
  ///
  /// It is always `collection.changed`, the value naming this member of its
  /// union, which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.collectionChanged;

  /// Always `collection` on this frame. It restates the family already encoded
  /// in `type`, so a consumer holding only the decoded payload never has to
  /// split the type string to learn what changed.
  final CollabChangeKind kind;

  /// Which mutation happened to the collection. This is the field that varies
  /// on this frame: refetch on a create or an update, drop the local copy on a
  /// delete.
  final CollabChangeAction action;

  /// Identifier of the collection that changed. It names the collection even
  /// when what moved was one of its members: the consumer refetches the group,
  /// so naming the itinerary or zone that entered or left would be both
  /// ambiguous and useless.
  final core.String id;

  /// The all-zero UUID. A collection has no parent itinerary, and the field is
  /// carried by every change frame, so it is filled with zeroes rather than
  /// omitted.
  final core.String itinerary_id;

  /// Identifier of the organization that owns the collection. Always present: a
  /// change to a personal collection, made from an individual account and owned
  /// by no organization, is not broadcast, so no event carries one.
  final core.String organization_id;

  /// Always 0. A collection is not revisioned, and the field is carried by
  /// every change frame, so it is filled with zero rather than omitted.
  final core.int revision;

  /// Identifier of the member whose action produced the change.
  final core.String actor_id;

  /// When the change occurred, as the server recorded it. A client that
  /// receives events out of order sorts on this rather than on arrival.
  final core.DateTime occurred_at;

  /// Reads a `CollabCollectionChangedEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabCollectionChangedEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabCollectionChangedEvent(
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
      (other is CollabCollectionChangedEvent &&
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
