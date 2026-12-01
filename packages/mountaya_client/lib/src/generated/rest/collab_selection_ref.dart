// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collab_selection_kind.dart';

/// A selected collaboration entity: its kind (segment or waypoint) and its
/// identifier. Null when the collaborator has nothing selected.
final class CollabSelectionRef {
  /// Creates a `CollabSelectionRef` from the properties it is given.
  const CollabSelectionRef({required this.kind, required this.id});

  /// Which kind of resource `id` names. A selection reaches segments and
  /// waypoints only, which is why this is narrower than the entity kind a lock
  /// carries.
  final CollabSelectionKind kind;

  /// Identifier of the selected entity.
  final core.String id;

  /// Reads a `CollabSelectionRef` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabSelectionRef fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabSelectionRef(
      kind: wire.field(map, 'kind', CollabSelectionKind.fromJson),
      id: wire.field(map, 'id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'kind': kind, 'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabSelectionRef && other.kind == kind && other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([kind, id]);
}
