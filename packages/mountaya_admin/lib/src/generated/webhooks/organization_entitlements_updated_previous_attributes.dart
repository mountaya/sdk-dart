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

import '../../../admin_schema.dart' as admin_schema;

/// The former value of each field an `organization.entitlements.updated`
/// event's change moved, as its `data.previous_attributes` carries them, each
/// typed as `OrganizationEntitlementsEventObject` types it.
final class OrganizationEntitlementsUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const OrganizationEntitlementsUpdatedPreviousAttributes({
    this.capabilities,
    this.studio_entitlements,
    this.moved = const {},
  });

  /// The capabilities the organization holds once this change was made.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.List<admin_schema.Capability>? capabilities;

  /// The studio features the organization's agreement grants once this change
  /// was made.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.List<rest_schema.StudioEntitlement>? studio_entitlements;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static OrganizationEntitlementsUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return OrganizationEntitlementsUpdatedPreviousAttributes(
      capabilities: wire.fieldOrNull(
        map,
        'capabilities',
        wire.listOf(admin_schema.Capability.fromJson),
      ),
      studio_entitlements: wire.fieldOrNull(
        map,
        'studio_entitlements',
        wire.listOf(rest_schema.StudioEntitlement.fromJson),
      ),
      moved: wire.keysOf(map, ['capabilities', 'studio_entitlements']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('capabilities')) 'capabilities': capabilities,
    if (moved.contains('studio_entitlements'))
      'studio_entitlements': studio_entitlements,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationEntitlementsUpdatedPreviousAttributes &&
          wire.same(other.capabilities, capabilities) &&
          wire.same(other.studio_entitlements, studio_entitlements) &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(capabilities),
    wire.hashOf(studio_entitlements),
    wire.hashOf(moved),
  ]);
}
