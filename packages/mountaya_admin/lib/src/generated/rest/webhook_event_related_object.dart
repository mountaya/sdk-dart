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

/// The object a webhook event is about, as a type and an identifier, so a
/// receiver routes the event before it reads `data`.
final class WebhookEventRelatedObject {
  /// Creates a `WebhookEventRelatedObject` from the properties it is given.
  const WebhookEventRelatedObject({required this.type, required this.id});

  /// The family of the event's type, which is the `object` of `data.object`
  /// too: `organization.member` for `organization.member.updated`.
  final core.String type;

  /// The identifier a read of the object takes: `data.object.id` for most
  /// kinds; a member's `user_id`; for a share link, the itinerary's or the
  /// collection's; for an itinerary or a zone of a collection, the itinerary's
  /// or the zone's; and for an organization's settings, entitlements, AI
  /// provider configuration and billing information, the organization's. A Data
  /// API subscription's, an invoice's and a payment method's are the payment
  /// provider's, and are not UUIDs.
  final core.String id;

  /// Reads a `WebhookEventRelatedObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEventRelatedObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEventRelatedObject(
      type: wire.field(map, 'type', wire.string),
      id: wire.field(map, 'id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'type': type, 'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEventRelatedObject &&
          other.type == type &&
          other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([type, id]);
}
