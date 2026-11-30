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

import 'subscription_status.dart';
import 'webhook_event_object.dart';

/// An organization's Data API subscription as a webhook event carries it: its
/// identifier, its status, whether it is paused, and when its period ends.
/// `getOrganizationBillingSubscription` reads its items and discount.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationSubscriptionEventObject implements WebhookEventObject {
  /// Creates an `OrganizationSubscriptionEventObject` from the properties it is
  /// given.
  const OrganizationSubscriptionEventObject({
    required this.id,
    required this.organization_id,
    required this.status,
    required this.paused,
    required this.cancel_at_period_end,
    required this.current_period_end_at,
  });

  /// The kind of object this is, always `organization.billing.subscription`:
  /// the family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.billing.subscription`, the value naming this
  /// member of its union, which the type writes itself.
  core.String get object => 'organization.billing.subscription';

  /// Identifier of the subscription, the payment provider's `sub_` identifier.
  /// It is not a UUID. An organization holds one Data API subscription at a
  /// time, and one opened after another ended carries another identifier: the
  /// events of one subscription share it.
  final core.String id;

  /// Identifier of the organization the subscription belongs to.
  final core.String organization_id;

  /// The subscription's status once this change was made.
  final SubscriptionStatus status;

  /// Whether collection on the subscription is paused.
  final core.bool paused;

  /// Whether the subscription ends when its current period does.
  final core.bool cancel_at_period_end;

  /// When the subscription's current period ends.
  final core.DateTime current_period_end_at;

  /// Reads an `OrganizationSubscriptionEventObject` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationSubscriptionEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSubscriptionEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      status: wire.field(map, 'status', SubscriptionStatus.fromJson),
      paused: wire.field(map, 'paused', wire.boolean),
      cancel_at_period_end: wire.field(
        map,
        'cancel_at_period_end',
        wire.boolean,
      ),
      current_period_end_at: wire.field(
        map,
        'current_period_end_at',
        wire.dateTime,
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'status': status,
    'paused': paused,
    'cancel_at_period_end': cancel_at_period_end,
    'current_period_end_at': wire.writeDateTime(current_period_end_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSubscriptionEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.status == status &&
          other.paused == paused &&
          other.cancel_at_period_end == cancel_at_period_end &&
          other.current_period_end_at == current_period_end_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    status,
    paused,
    cancel_at_period_end,
    current_period_end_at,
  ]);
}
