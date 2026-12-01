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

import 'notification_preference_update.dart';

/// The notification emails to turn on or off. A notification left out keeps its
/// setting.
final class NotificationPreferencesUpdateParams {
  /// Creates a `NotificationPreferencesUpdateParams` from the properties it is
  /// given.
  const NotificationPreferencesUpdateParams({required this.notifications});

  /// One entry per notification to set, at least one, each notification at most
  /// once: naming one twice is a `400` naming the second.
  final core.List<NotificationPreferenceUpdate> notifications;

  /// Reads a `NotificationPreferencesUpdateParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static NotificationPreferencesUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return NotificationPreferencesUpdateParams(
      notifications: wire.field(
        map,
        'notifications',
        wire.listOf(NotificationPreferenceUpdate.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'notifications': [for (final e0 in notifications) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is NotificationPreferencesUpdateParams &&
          wire.same(other.notifications, notifications));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(notifications)]);
}
