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
import 'collab_entity_kind.dart';

/// A lockable collaboration entity: its kind and its identifier. Used by the
/// lock and draft collaboration signals.
///
/// The kinds are named by CollabEntityKind and are deliberately not restated
/// here, so this description cannot fall out of step with them. A segment group
/// is lockable like the rest.
final class CollabEntity {
  /// Creates a `CollabEntity` from the properties it is given.
  const CollabEntity({required this.kind, required this.id});

  /// Which kind of resource `id` names. The id alone is ambiguous across the
  /// four, so read this before resolving it.
  final CollabEntityKind kind;

  /// Identifier of the entity, within the kind `kind` names. It is unique per
  /// kind rather than across them, so the pair is what identifies an entity.
  final core.String id;

  /// Reads a `CollabEntity` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabEntity fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabEntity(
      kind: wire.field(map, 'kind', CollabEntityKind.fromJson),
      id: wire.field(map, 'id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'kind': kind, 'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabEntity && other.kind == kind && other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([kind, id]);
}
