// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/studio_entitlement.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'capability.dart';
import 'webhook_event_object.dart';

/// What an organization holds, as a webhook event carries it: its capabilities
/// and the studio features its agreement grants.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationEntitlementsEventObject implements WebhookEventObject {
  /// Creates an `OrganizationEntitlementsEventObject` from the properties it is
  /// given.
  const OrganizationEntitlementsEventObject({
    required this.organization_id,
    required this.capabilities,
    required this.studio_entitlements,
  });

  /// The kind of object this is, always `organization.entitlements`: the family
  /// of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.entitlements`, the value naming this member of
  /// its union, which the type writes itself.
  core.String get object => 'organization.entitlements';

  /// Identifier of the organization.
  final core.String organization_id;

  /// The capabilities the organization holds once this change was made.
  final core.List<Capability> capabilities;

  /// The studio features the organization's agreement grants once this change
  /// was made.
  final core.List<StudioEntitlement> studio_entitlements;

  /// Reads an `OrganizationEntitlementsEventObject` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationEntitlementsEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationEntitlementsEventObject(
      organization_id: wire.field(map, 'organization_id', wire.string),
      capabilities: wire.field(
        map,
        'capabilities',
        wire.listOf(Capability.fromJson),
      ),
      studio_entitlements: wire.field(
        map,
        'studio_entitlements',
        wire.listOf(StudioEntitlement.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'organization_id': organization_id,
    'capabilities': capabilities,
    'studio_entitlements': studio_entitlements,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationEntitlementsEventObject &&
          other.organization_id == organization_id &&
          wire.same(other.capabilities, capabilities) &&
          wire.same(other.studio_entitlements, studio_entitlements));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    organization_id,
    wire.hashOf(capabilities),
    wire.hashOf(studio_entitlements),
  ]);
}
