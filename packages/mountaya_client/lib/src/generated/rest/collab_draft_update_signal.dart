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
import 'collab_signal_params.dart';
import 'collab_signal_type.dart';

/// Collaboration signal broadcasting an uncommitted draft of an entity the
/// caller is editing. The caller must already hold the entity's soft lock; a
/// draft from a non-holder is refused with 409 Conflict. The server stamps the
/// caller's user id onto the broadcast; a client-supplied user id is never
/// trusted.
final class CollabDraftUpdateSignal implements CollabSignalParams {
  /// Creates a `CollabDraftUpdateSignal` from the properties it is given.
  const CollabDraftUpdateSignal({required this.entity, required this.draft});

  /// Always `draft.update` on this signal, and what the server routes it on.
  /// The enum carries every signal a client may send on a collaboration
  /// session.
  ///
  /// It is always `draft.update`, the value naming this member of its union,
  /// which the type writes itself.
  CollabSignalType get type => CollabSignalType.draftUpdate;

  /// Which entity the draft belongs to, by kind and identifier. The caller must
  /// already hold this entity's lock.
  final CollabEntity entity;

  /// The opaque draft payload, forwarded verbatim to the other members. Its
  /// shape is owned by the client and not interpreted by Mountaya. At most 64
  /// top-level fields, and no larger than the 4 MiB the whole signal may weigh.
  final core.Map<core.String, core.Object?> draft;

  /// Reads a `CollabDraftUpdateSignal` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabDraftUpdateSignal fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabDraftUpdateSignal(
      entity: wire.field(map, 'entity', CollabEntity.fromJson),
      draft: wire.field(map, 'draft', wire.mapOf(wire.any)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'entity': entity.toJson(),
    'draft': draft,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabDraftUpdateSignal &&
          other.entity == entity &&
          wire.same(other.draft, draft));

  @core.override
  core.int get hashCode => core.Object.hashAll([entity, wire.hashOf(draft)]);
}
