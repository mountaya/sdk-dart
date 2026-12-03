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

/// Stream frame announcing that the soft edit lock on an entity was given up,
/// so the other members can clear its badge and edit it themselves. It follows
/// either a lock release signal from the holder or a connection of the holder's
/// closing, one frame per lock released. A closing connection releases the
/// locks held through it even while the member has another connection open, and
/// the member's last connection releases every lock they still held.
///
/// Releasing a lock nobody holds changes nothing and produces no frame, and so
/// does a lock that lapses on its own: the next lock snapshot stops listing it.
final class CollabLockReleasedEvent implements CollabStreamEvent {
  /// Creates a `CollabLockReleasedEvent` from the properties it is given.
  const CollabLockReleasedEvent({required this.entity, required this.user_id});

  /// Always `lock.released` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `lock.released`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.lockReleased;

  /// Which entity the lock was released on, by kind and identifier.
  final CollabEntity entity;

  /// Identifier of the member who released the lock.
  final core.String user_id;

  /// Reads a `CollabLockReleasedEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabLockReleasedEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabLockReleasedEvent(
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
      (other is CollabLockReleasedEvent &&
          other.entity == entity &&
          other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([entity, user_id]);
}
