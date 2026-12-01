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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'notification_type.dart';

/// Whether to send a member one notification email.
final class NotificationPreferenceUpdate {
  /// Creates a `NotificationPreferenceUpdate` from the properties it is given.
  const NotificationPreferenceUpdate({
    required this.notification,
    required this.email,
  });

  /// The notification. A locked one, a security notification, is a `400` naming
  /// it, and so is one the member is not listed for, such as a webhook
  /// endpoint's for a member who is neither owner nor admin.
  final NotificationType notification;

  /// Whether the member is sent it by email.
  final core.bool email;

  /// Reads a `NotificationPreferenceUpdate` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static NotificationPreferenceUpdate fromJson(core.Object? json) {
    final map = wire.object(json);
    return NotificationPreferenceUpdate(
      notification: wire.field(map, 'notification', NotificationType.fromJson),
      email: wire.field(map, 'email', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'notification': notification,
    'email': email,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is NotificationPreferenceUpdate &&
          other.notification == notification &&
          other.email == email);

  @core.override
  core.int get hashCode => core.Object.hashAll([notification, email]);
}
