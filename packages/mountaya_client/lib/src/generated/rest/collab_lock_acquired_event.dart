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
import 'collab_entity.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame announcing that a member took the soft edit lock on an entity,
/// so the other members can badge it as being edited and hold back their own
/// writes. It follows a lock acquire signal the holder sent and that the server
/// granted; a refused request produces no frame.
///
/// It is a delta between snapshots and can only ever add to a lock set; the
/// authoritative set is the lock snapshot.
final class CollabLockAcquiredEvent implements CollabStreamEvent {
  /// Creates a `CollabLockAcquiredEvent` from the properties it is given.
  const CollabLockAcquiredEvent({required this.entity, required this.user_id});

  /// Always `lock.acquired` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `lock.acquired`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.lockAcquired;

  /// Which entity the lock was taken on, by kind and identifier.
  final CollabEntity entity;

  /// Identifier of the member who holds the lock.
  final core.String user_id;

  /// Reads a `CollabLockAcquiredEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabLockAcquiredEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabLockAcquiredEvent(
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
      (other is CollabLockAcquiredEvent &&
          other.entity == entity &&
          other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([entity, user_id]);
}
