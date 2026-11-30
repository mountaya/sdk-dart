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

/// The person a notification email was sent to. It names who received the email
/// and never what it said: the content of a notification is not kept. A member
/// is named by their account, and `email` is the address that account holds
/// when the delivery is read, answered only while the account is still a member
/// of the organization: an address is never kept beyond the account it belongs
/// to, and never answered once that person has left. An invitation's address,
/// which the organization typed, is kept with the delivery. Either way at least
/// one of the two is present.
final class WebhookDeliveryRecipient {
  /// Creates a `WebhookDeliveryRecipient` from the properties it is given.
  const WebhookDeliveryRecipient({this.user_id, this.email});

  /// Identifier of the recipient's account. Absent for an invitation, which is
  /// sent to the address invited whatever account it belongs to, so the
  /// delivery never tells whether one does.
  final core.String? user_id;

  /// The address of the invitation the email was sent for, or the address the
  /// recipient's account holds when the delivery is read. Absent beside a
  /// `user_id` when that account has left the organization or been deleted, or
  /// when its address could not be read just then: the delivery is answered all
  /// the same, and a later read may carry it.
  final core.String? email;

  /// Reads a `WebhookDeliveryRecipient` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryRecipient fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryRecipient(
      user_id: wire.fieldOrNull(map, 'user_id', wire.string),
      email: wire.fieldOrNull(map, 'email', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'user_id': ?user_id,
    'email': ?email,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryRecipient &&
          other.user_id == user_id &&
          other.email == email);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id, email]);
}
