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

import '../wire.dart' as wire;
import 'collab_entity.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame announcing that a member dropped their uncommitted draft of an
/// entity, so the other members stop previewing it. It is the broadcast of a
/// draft clear signal from the member holding that entity's soft lock, with the
/// sender's identity stamped on by the server rather than taken from what the
/// client sent.
///
/// It is live-only: it carries no stream id and is never replayed. Clearing a
/// draft says nothing about whether the edit was saved; a change frame is what
/// reports that.
final class CollabDraftClearEvent implements CollabStreamEvent {
  /// Creates a `CollabDraftClearEvent` from the properties it is given.
  const CollabDraftClearEvent({required this.entity, required this.user_id});

  /// Always `draft.clear` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type a
  /// collaboration stream can send.
  ///
  /// It is always `draft.clear`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.draftClear;

  /// Which entity's draft was cleared, by kind and identifier.
  final CollabEntity entity;

  /// Identifier of the member whose draft was cleared.
  final core.String user_id;

  /// Reads a `CollabDraftClearEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabDraftClearEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabDraftClearEvent(
      entity: wire.field(map, 'entity', CollabEntity.fromJson),
      user_id: wire.field(map, 'user_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'entity': entity.toJson(),
    'user_id': user_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabDraftClearEvent &&
          other.entity == entity &&
          other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([entity, user_id]);
}
