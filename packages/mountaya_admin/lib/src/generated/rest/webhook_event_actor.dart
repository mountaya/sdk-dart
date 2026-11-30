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

import 'webhook_event_actor_type.dart';

/// Who made the change a webhook event records.
final class WebhookEventActor {
  /// Creates a `WebhookEventActor` from the properties it is given.
  const WebhookEventActor({required this.type, this.user_id, this.key_id});

  /// What kind of actor it is.
  final WebhookEventActorType type;

  /// Identifier of the person, when `type` is `user`. Absent on
  /// `organization.invitation.declined`: its actor is the person invited, whom
  /// the invitation names by the address it was sent to, and an organization is
  /// not told which account answers an invitation it made to an address.
  final core.String? user_id;

  /// Identifier of the publishable key the request was made with: always when
  /// `type` is `key`, and when `type` is `user` and the person acted through a
  /// key rather than signed in to Mountaya's web application.
  final core.String? key_id;

  /// Reads a `WebhookEventActor` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WebhookEventActor fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEventActor(
      type: wire.field(map, 'type', WebhookEventActorType.fromJson),
      user_id: wire.fieldOrNull(map, 'user_id', wire.string),
      key_id: wire.fieldOrNull(map, 'key_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'user_id': ?user_id,
    'key_id': ?key_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEventActor &&
          other.type == type &&
          other.user_id == user_id &&
          other.key_id == key_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([type, user_id, key_id]);
}
