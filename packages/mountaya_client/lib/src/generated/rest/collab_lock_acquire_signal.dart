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
import 'collab_signal_params.dart';
import 'collab_signal_type.dart';

/// Collaboration signal requesting the soft edit lock on an entity. On success
/// the server broadcasts a lock.acquired event; when another member already
/// holds the lock the request is refused with 409 Conflict naming the holder.
///
/// A lock lasts 60 seconds from the acquire. The member's open editor stream
/// for the resource keeps it alive for as long as that connection lasts, and
/// sending this signal again renews it; without either, it lapses. A lapse
/// produces no `lock.released`: the next `lock.snapshot` stops listing the
/// lock, and a draft signal on the entity is then refused with 409 naming the
/// all-zero holder.
final class CollabLockAcquireSignal implements CollabSignalParams {
  /// Creates a `CollabLockAcquireSignal` from the properties it is given.
  const CollabLockAcquireSignal({required this.entity});

  /// Always `lock.acquire` on this signal, and what the server routes it on.
  /// The enum carries every signal a client may send on a collaboration
  /// session.
  ///
  /// It is always `lock.acquire`, the value naming this member of its union,
  /// which the type writes itself.
  CollabSignalType get type => CollabSignalType.lockAcquire;

  /// Which entity to take the lock on, by kind and identifier.
  final CollabEntity entity;

  /// Reads a `CollabLockAcquireSignal` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabLockAcquireSignal fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabLockAcquireSignal(
      entity: wire.field(map, 'entity', CollabEntity.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'entity': entity.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabLockAcquireSignal && other.entity == entity);

  @core.override
  core.int get hashCode => core.Object.hashAll([entity]);
}
