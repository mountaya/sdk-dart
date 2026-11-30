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

/// A reference to a user by id alone. Resources name their author with this
/// (`created_by`). No operation resolves an arbitrary user id: a display name
/// is found by matching the id against `getOrganizationMembers`, which lists
/// the organization's members with the name each has set, so an author who has
/// since left the organization, or who never set a name, has none to show.
final class RelationToUser {
  /// Creates a `RelationToUser` from the properties it is given.
  const RelationToUser({required this.id});

  /// Identifier of the user this relation is about.
  final core.String id;

  /// Reads a `RelationToUser` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static RelationToUser fromJson(core.Object? json) {
    final map = wire.object(json);
    return RelationToUser(id: wire.field(map, 'id', wire.string));
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is RelationToUser && other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([id]);
}
