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

/// Whether a member receives one notification email about an organization.
final class NotificationPreference {
  /// Creates a `NotificationPreference` from the properties it is given.
  const NotificationPreference({
    required this.notification,
    required this.email,
    required this.locked,
    required this.locked_reason,
  });

  /// The notification.
  final NotificationType notification;

  /// Whether the member is sent it by email. On by default.
  final core.bool email;

  /// Whether the member may turn it off. A security notification is always
  /// sent, and is locked.
  final core.bool locked;

  /// Why it cannot be turned off, in the request's `Accept-Language`, null on a
  /// notification that can.
  final core.String? locked_reason;

  /// Reads a `NotificationPreference` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static NotificationPreference fromJson(core.Object? json) {
    final map = wire.object(json);
    return NotificationPreference(
      notification: wire.field(map, 'notification', NotificationType.fromJson),
      email: wire.field(map, 'email', wire.boolean),
      locked: wire.field(map, 'locked', wire.boolean),
      locked_reason: wire.fieldOrNull(map, 'locked_reason', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'notification': notification,
    'email': email,
    'locked': locked,
    'locked_reason': locked_reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is NotificationPreference &&
          other.notification == notification &&
          other.email == email &&
          other.locked == locked &&
          other.locked_reason == locked_reason);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([notification, email, locked, locked_reason]);
}
