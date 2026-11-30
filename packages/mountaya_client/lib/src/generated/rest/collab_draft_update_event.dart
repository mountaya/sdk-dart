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
import 'collab_entity.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame carrying a member's uncommitted draft of an entity they are
/// editing, so the other members see the edit in progress before it is saved.
/// It is the broadcast of a draft update signal from the member holding that
/// entity's soft lock, with the sender's identity stamped on by the server
/// rather than taken from what the client sent.
///
/// It is live-only: it carries no stream id and is never replayed. A draft is
/// not the resource, and nothing in it has been saved, so a consumer renders it
/// as a preview and still reads the resource itself from the change frames.
final class CollabDraftUpdateEvent implements CollabStreamEvent {
  /// Creates a `CollabDraftUpdateEvent` from the properties it is given.
  const CollabDraftUpdateEvent({
    required this.entity,
    required this.user_id,
    required this.draft,
  });

  /// Always `draft.update` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `draft.update`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.draftUpdate;

  /// Which entity the broadcast draft belongs to, by kind and identifier.
  final CollabEntity entity;

  /// Identifier of the member whose draft this is.
  final core.String user_id;

  /// The draft payload, forwarded verbatim from the member who sent it. Its
  /// shape is agreed between the clients sharing the session and is not
  /// interpreted on the way through.
  final core.Map<core.String, core.Object?> draft;

  /// Reads a `CollabDraftUpdateEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabDraftUpdateEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabDraftUpdateEvent(
      entity: wire.field(map, 'entity', CollabEntity.fromJson),
      user_id: wire.field(map, 'user_id', wire.string),
      draft: wire.field(map, 'draft', wire.mapOf(wire.any)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'entity': entity.toJson(),
    'user_id': user_id,
    'draft': draft,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabDraftUpdateEvent &&
          other.entity == entity &&
          other.user_id == user_id &&
          wire.same(other.draft, draft));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([entity, user_id, wire.hashOf(draft)]);
}
