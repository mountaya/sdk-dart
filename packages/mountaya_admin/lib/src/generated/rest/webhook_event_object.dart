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

import 'ai_provider_config_event_object.dart';
import 'billing_info_event_object.dart';
import 'collection_event_object.dart';
import 'collection_itinerary_event_object.dart';
import 'collection_share_link_event_object.dart';
import 'collection_zone_event_object.dart';
import 'invoice_event_object.dart';
import 'itinerary_event_object.dart';
import 'itinerary_segment_event_object.dart';
import 'itinerary_segment_group_event_object.dart';
import 'itinerary_share_link_event_object.dart';
import 'itinerary_waypoint_event_object.dart';
import 'organization_entitlements_event_object.dart';
import 'organization_event_object.dart';
import 'organization_invitation_event_object.dart';
import 'organization_member_event_object.dart';
import 'organization_settings_event_object.dart';
import 'organization_subscription_event_object.dart';
import 'payment_method_event_object.dart';
import 'publishable_key_event_object.dart';
import 'secret_key_event_object.dart';
import 'unknown_webhook_event_object.dart';
import 'webhook_endpoint_event_object.dart';
import 'zone_event_object.dart';

/// The object a webhook event carries at `data.object`: one lean object per
/// kind, told apart by its `object`, which is the family of the event's type.
///
/// Each member names itself by its `object`. A member this build has never seen
/// decodes as `UnknownWebhookEventObject`, holding the object that arrived, so
/// a member the contract adds decodes in a build made before it and breaks no
/// `switch`.
abstract class WebhookEventObject {
  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson();

  /// Reads the member the object's `object` names, or an
  /// `UnknownWebhookEventObject` for one this build has never seen.
  static WebhookEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return switch (map['object']) {
      'organization' => OrganizationEventObject.fromJson(map),
      'organization.member' => OrganizationMemberEventObject.fromJson(map),
      'organization.invitation' => OrganizationInvitationEventObject.fromJson(
        map,
      ),
      'collection' => CollectionEventObject.fromJson(map),
      'collection.itinerary' => CollectionItineraryEventObject.fromJson(map),
      'collection.zone' => CollectionZoneEventObject.fromJson(map),
      'collection.share_link' => CollectionShareLinkEventObject.fromJson(map),
      'itinerary' => ItineraryEventObject.fromJson(map),
      'itinerary.segment' => ItinerarySegmentEventObject.fromJson(map),
      'itinerary.segment_group' => ItinerarySegmentGroupEventObject.fromJson(
        map,
      ),
      'itinerary.waypoint' => ItineraryWaypointEventObject.fromJson(map),
      'itinerary.share_link' => ItineraryShareLinkEventObject.fromJson(map),
      'zone' => ZoneEventObject.fromJson(map),
      'organization.publishable_key' => PublishableKeyEventObject.fromJson(map),
      'organization.secret_key' => SecretKeyEventObject.fromJson(map),
      'organization.ai_provider_config' => AiProviderConfigEventObject.fromJson(
        map,
      ),
      'organization.settings' => OrganizationSettingsEventObject.fromJson(map),
      'organization.entitlements' =>
        OrganizationEntitlementsEventObject.fromJson(map),
      'organization.billing.subscription' =>
        OrganizationSubscriptionEventObject.fromJson(map),
      'organization.billing.invoice' => InvoiceEventObject.fromJson(map),
      'organization.billing.payment_method' =>
        PaymentMethodEventObject.fromJson(map),
      'organization.billing.info' => BillingInfoEventObject.fromJson(map),
      'organization.webhook_endpoint' => WebhookEndpointEventObject.fromJson(
        map,
      ),
      _ => UnknownWebhookEventObject(map),
    };
  }
}
