// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The former value of each field an `organization.member.updated` event's
/// change moved, as its `data.previous_attributes` carries them, each typed as
/// `OrganizationMemberEventObject` types it.
final class OrganizationMemberUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const OrganizationMemberUpdatedPreviousAttributes({
    this.role,
    this.moved = const {},
  });

  /// The role the member holds once this change was made, or held when they
  /// left.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final rest_schema.OrganizationRole? role;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static OrganizationMemberUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return OrganizationMemberUpdatedPreviousAttributes(
      role: wire.fieldOrNull(
        map,
        'role',
        rest_schema.OrganizationRole.fromJson,
      ),
      moved: wire.keysOf(map, ['role']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('role')) 'role': role,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationMemberUpdatedPreviousAttributes &&
          other.role == role &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([role, wire.hashOf(moved)]);
}
