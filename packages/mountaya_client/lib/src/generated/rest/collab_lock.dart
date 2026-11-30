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

/// One held soft edit lock: the locked entity and the member holding it. It is
/// the entry shape inside a lock snapshot, so a client can badge the entities
/// somebody else is already editing.
final class CollabLock {
  /// Creates a `CollabLock` from the properties it is given.
  const CollabLock({required this.entity, required this.user_id});

  /// Which entity this lock is held on, by kind and identifier.
  final CollabEntity entity;

  /// Identifier of the member holding the lock.
  final core.String user_id;

  /// Reads a `CollabLock` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static CollabLock fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabLock(
      entity: wire.field(map, 'entity', CollabEntity.fromJson),
      user_id: wire.field(map, 'user_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'entity': entity.toJson(),
    'user_id': user_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabLock &&
          other.entity == entity &&
          other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([entity, user_id]);
}
