// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// An organization's Map Publishing settings as a webhook event carries them:
/// whose they are, and their version. `getOrganizationSettings` reads the
/// settings themselves.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationSettingsEventObject implements WebhookEventObject {
  /// Creates an `OrganizationSettingsEventObject` from the properties it is
  /// given.
  const OrganizationSettingsEventObject({
    required this.organization_id,
    required this.version,
  });

  /// The kind of object this is, always `organization.settings`: the family of
  /// the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.settings`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'organization.settings';

  /// Identifier of the organization the settings belong to.
  final core.String organization_id;

  /// The settings's version once this change was made. It climbs with every
  /// change a read of the settings shows, so of two events about one settings
  /// the one carrying the higher `version` is the later state: events are not
  /// delivered in order.
  final core.int version;

  /// Reads an `OrganizationSettingsEventObject` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationSettingsEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSettingsEventObject(
      organization_id: wire.field(map, 'organization_id', wire.string),
      version: wire.field(map, 'version', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'organization_id': organization_id,
    'version': version,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSettingsEventObject &&
          other.organization_id == organization_id &&
          other.version == version);

  @core.override
  core.int get hashCode => core.Object.hashAll([organization_id, version]);
}
