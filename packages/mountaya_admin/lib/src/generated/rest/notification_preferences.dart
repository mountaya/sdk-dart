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

import 'notification_preference.dart';

/// Which notification emails about an organization a member receives. A member
/// is sent each one unless they turned it off, and a security notification is
/// always sent.
final class NotificationPreferences {
  /// Creates a `NotificationPreferences` from the properties it is given.
  const NotificationPreferences({
    required this.organization_id,
    required this.user_id,
    required this.notifications,
  });

  /// Identifier of the organization the notifications are about.
  final core.String organization_id;

  /// Identifier of the member, the user the session token names.
  final core.String user_id;

  /// One entry per notification the member can receive in the organization: the
  /// security notifications, `member-role-changed` and `member-removed`, locked
  /// on; `collection-deleted`; and for an owner or an admin,
  /// `webhook-endpoint-failing` and `webhook-endpoint-disabled`. The
  /// `invitation` email goes to an address before it is a member's, and is
  /// never listed.
  final core.List<NotificationPreference> notifications;

  /// Reads a `NotificationPreferences` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static NotificationPreferences fromJson(core.Object? json) {
    final map = wire.object(json);
    return NotificationPreferences(
      organization_id: wire.field(map, 'organization_id', wire.string),
      user_id: wire.field(map, 'user_id', wire.string),
      notifications: wire.field(
        map,
        'notifications',
        wire.listOf(NotificationPreference.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'organization_id': organization_id,
    'user_id': user_id,
    'notifications': [for (final e0 in notifications) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is NotificationPreferences &&
          other.organization_id == organization_id &&
          other.user_id == user_id &&
          wire.same(other.notifications, notifications));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    organization_id,
    user_id,
    wire.hashOf(notifications),
  ]);
}
