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

import '../../../admin_schema.dart' as admin_schema;
import 'collection_created_event.dart';
import 'collection_deleted_event.dart';
import 'collection_itinerary_added_event.dart';
import 'collection_itinerary_moved_event.dart';
import 'collection_itinerary_removed_event.dart';
import 'collection_share_link_created_event.dart';
import 'collection_share_link_deleted_event.dart';
import 'collection_share_link_rotated_event.dart';
import 'collection_updated_event.dart';
import 'collection_zone_added_event.dart';
import 'collection_zone_removed_event.dart';
import 'itinerary_created_event.dart';
import 'itinerary_deleted_event.dart';
import 'itinerary_published_event.dart';
import 'itinerary_segment_converted_event.dart';
import 'itinerary_segment_created_event.dart';
import 'itinerary_segment_deleted_event.dart';
import 'itinerary_segment_group_created_event.dart';
import 'itinerary_segment_group_deleted_event.dart';
import 'itinerary_segment_group_updated_event.dart';
import 'itinerary_segment_merged_event.dart';
import 'itinerary_segment_split_event.dart';
import 'itinerary_segment_updated_event.dart';
import 'itinerary_share_link_created_event.dart';
import 'itinerary_share_link_deleted_event.dart';
import 'itinerary_share_link_rotated_event.dart';
import 'itinerary_unpublished_event.dart';
import 'itinerary_updated_event.dart';
import 'itinerary_waypoint_created_event.dart';
import 'itinerary_waypoint_deleted_event.dart';
import 'itinerary_waypoint_updated_event.dart';
import 'organization_ai_provider_config_created_event.dart';
import 'organization_ai_provider_config_deleted_event.dart';
import 'organization_ai_provider_config_updated_event.dart';
import 'organization_billing_info_updated_event.dart';
import 'organization_billing_invoice_paid_event.dart';
import 'organization_billing_invoice_payment_action_required_event.dart';
import 'organization_billing_invoice_payment_failed_event.dart';
import 'organization_billing_payment_method_attached_event.dart';
import 'organization_billing_payment_method_detached_event.dart';
import 'organization_billing_payment_method_updated_event.dart';
import 'organization_billing_subscription_canceled_event.dart';
import 'organization_billing_subscription_created_event.dart';
import 'organization_billing_subscription_paused_event.dart';
import 'organization_billing_subscription_resumed_event.dart';
import 'organization_billing_subscription_updated_event.dart';
import 'organization_created_event.dart';
import 'organization_entitlements_updated_event.dart';
import 'organization_invitation_accepted_event.dart';
import 'organization_invitation_created_event.dart';
import 'organization_invitation_declined_event.dart';
import 'organization_invitation_deleted_event.dart';
import 'organization_invitation_expired_event.dart';
import 'organization_invitation_revoked_event.dart';
import 'organization_member_created_event.dart';
import 'organization_member_deleted_event.dart';
import 'organization_member_updated_event.dart';
import 'organization_publishable_key_created_event.dart';
import 'organization_publishable_key_revoked_event.dart';
import 'organization_publishable_key_updated_event.dart';
import 'organization_secret_key_created_event.dart';
import 'organization_secret_key_revoked_event.dart';
import 'organization_secret_key_updated_event.dart';
import 'organization_settings_updated_event.dart';
import 'organization_updated_event.dart';
import 'organization_webhook_endpoint_created_event.dart';
import 'organization_webhook_endpoint_deleted_event.dart';
import 'organization_webhook_endpoint_disabled_event.dart';
import 'organization_webhook_endpoint_enabled_event.dart';
import 'organization_webhook_endpoint_failing_event.dart';
import 'organization_webhook_endpoint_recovered_event.dart';
import 'organization_webhook_endpoint_secret_rotated_event.dart';
import 'organization_webhook_endpoint_updated_event.dart';
import 'unknown_webhook_event.dart';
import 'zone_created_event.dart';
import 'zone_deleted_event.dart';
import 'zone_published_event.dart';
import 'zone_unpublished_event.dart';
import 'zone_updated_event.dart';

/// A webhook event as Mountaya delivers it to an endpoint, typed by its `type`:
/// one class extending it to each public type the contract's `webhooks` lists,
/// carrying every member of the envelope, the object the type carries at
/// `data.object` and, at `data.previous_attributes`, the former value of each
/// field its change moved.
///
/// An event this build cannot type is an `UnknownWebhookEvent`, holding the
/// contract's envelope: one of a type it does not know, which a later contract
/// adds, or one whose payload its types do not read. It is delivered rather
/// than refused, so a receiver still acknowledges it and deduplicates it by its
/// `id`. The family is not `sealed`, so a type the contract adds breaks no
/// receiver's `switch`.
abstract class WebhookEvent {
  /// An event of [envelope].
  const WebhookEvent({required this.envelope});

  /// The event as the contract's envelope reads it, every member of which the
  /// getters read.
  final admin_schema.WebhookEvent envelope;

  /// Identifier of the event. Its leading bits are the moment it was recorded,
  /// so identifiers sort by time. A delivery can arrive more than once, so a
  /// receiver deduplicates on it.
  core.String get id => envelope.id;

  /// Always `webhook_event`.
  ///
  /// It is always `webhook_event`, which the type writes itself.
  core.String get object => envelope.object;

  /// What happened. The family before its last dot names the kind of
  /// `data.object`.
  admin_schema.WebhookEventType get type => envelope.type;

  /// The contract version the payload follows: the `info.version` of the
  /// document that describes it.
  core.String get api_version => envelope.api_version;

  /// When the change was made.
  core.DateTime get created_at => envelope.created_at;

  /// Identifier of the organization the change was made in.
  core.String get organization_id => envelope.organization_id;

  /// The task that recorded the event: the resource's path and what was done,
  /// such as `organization.member.update`. The contract's `tasks.yaml` lists
  /// every task with what triggers it and the event types it records.
  core.String get task => envelope.task;

  /// The object the event is about.
  admin_schema.WebhookEventRelatedObject get related_object =>
      envelope.related_object;

  /// The request that made the change, a change made signed in to Mountaya's
  /// web application or by Mountaya's staff included. Null only when Mountaya
  /// made the change on its own: a schedule, work finished after a request was
  /// answered, or the payment provider's report.
  admin_schema.WebhookEventRequest? get request => envelope.request;

  /// Who made the change.
  admin_schema.WebhookEventActor get actor => envelope.actor;

  /// Reads the event a delivery's body holds, typed by its `type`, or an
  /// `UnknownWebhookEvent` where this build cannot type it.
  ///
  /// It throws a `FormatException` where the body holds no envelope at all.
  static WebhookEvent fromJson(core.Object? json) {
    final envelope = _envelope(json);
    final core.String type = envelope.type;
    try {
      final typed = switch (type) {
        'collection.created' => CollectionCreatedEvent.fromEnvelope(envelope),
        'collection.deleted' => CollectionDeletedEvent.fromEnvelope(envelope),
        'collection.itinerary.added' =>
          CollectionItineraryAddedEvent.fromEnvelope(envelope),
        'collection.itinerary.moved' =>
          CollectionItineraryMovedEvent.fromEnvelope(envelope),
        'collection.itinerary.removed' =>
          CollectionItineraryRemovedEvent.fromEnvelope(envelope),
        'collection.share_link.created' =>
          CollectionShareLinkCreatedEvent.fromEnvelope(envelope),
        'collection.share_link.deleted' =>
          CollectionShareLinkDeletedEvent.fromEnvelope(envelope),
        'collection.share_link.rotated' =>
          CollectionShareLinkRotatedEvent.fromEnvelope(envelope),
        'collection.updated' => CollectionUpdatedEvent.fromEnvelope(envelope),
        'collection.zone.added' => CollectionZoneAddedEvent.fromEnvelope(
          envelope,
        ),
        'collection.zone.removed' => CollectionZoneRemovedEvent.fromEnvelope(
          envelope,
        ),
        'itinerary.created' => ItineraryCreatedEvent.fromEnvelope(envelope),
        'itinerary.deleted' => ItineraryDeletedEvent.fromEnvelope(envelope),
        'itinerary.published' => ItineraryPublishedEvent.fromEnvelope(envelope),
        'itinerary.segment.converted' =>
          ItinerarySegmentConvertedEvent.fromEnvelope(envelope),
        'itinerary.segment.created' =>
          ItinerarySegmentCreatedEvent.fromEnvelope(envelope),
        'itinerary.segment.deleted' =>
          ItinerarySegmentDeletedEvent.fromEnvelope(envelope),
        'itinerary.segment.merged' => ItinerarySegmentMergedEvent.fromEnvelope(
          envelope,
        ),
        'itinerary.segment.split' => ItinerarySegmentSplitEvent.fromEnvelope(
          envelope,
        ),
        'itinerary.segment.updated' =>
          ItinerarySegmentUpdatedEvent.fromEnvelope(envelope),
        'itinerary.segment_group.created' =>
          ItinerarySegmentGroupCreatedEvent.fromEnvelope(envelope),
        'itinerary.segment_group.deleted' =>
          ItinerarySegmentGroupDeletedEvent.fromEnvelope(envelope),
        'itinerary.segment_group.updated' =>
          ItinerarySegmentGroupUpdatedEvent.fromEnvelope(envelope),
        'itinerary.share_link.created' =>
          ItineraryShareLinkCreatedEvent.fromEnvelope(envelope),
        'itinerary.share_link.deleted' =>
          ItineraryShareLinkDeletedEvent.fromEnvelope(envelope),
        'itinerary.share_link.rotated' =>
          ItineraryShareLinkRotatedEvent.fromEnvelope(envelope),
        'itinerary.unpublished' => ItineraryUnpublishedEvent.fromEnvelope(
          envelope,
        ),
        'itinerary.updated' => ItineraryUpdatedEvent.fromEnvelope(envelope),
        'itinerary.waypoint.created' =>
          ItineraryWaypointCreatedEvent.fromEnvelope(envelope),
        'itinerary.waypoint.deleted' =>
          ItineraryWaypointDeletedEvent.fromEnvelope(envelope),
        'itinerary.waypoint.updated' =>
          ItineraryWaypointUpdatedEvent.fromEnvelope(envelope),
        'organization.ai_provider_config.created' =>
          OrganizationAiProviderConfigCreatedEvent.fromEnvelope(envelope),
        'organization.ai_provider_config.deleted' =>
          OrganizationAiProviderConfigDeletedEvent.fromEnvelope(envelope),
        'organization.ai_provider_config.updated' =>
          OrganizationAiProviderConfigUpdatedEvent.fromEnvelope(envelope),
        'organization.billing.info.updated' =>
          OrganizationBillingInfoUpdatedEvent.fromEnvelope(envelope),
        'organization.billing.invoice.paid' =>
          OrganizationBillingInvoicePaidEvent.fromEnvelope(envelope),
        'organization.billing.invoice.payment_action_required' =>
          OrganizationBillingInvoicePaymentActionRequiredEvent.fromEnvelope(
            envelope,
          ),
        'organization.billing.invoice.payment_failed' =>
          OrganizationBillingInvoicePaymentFailedEvent.fromEnvelope(envelope),
        'organization.billing.payment_method.attached' =>
          OrganizationBillingPaymentMethodAttachedEvent.fromEnvelope(envelope),
        'organization.billing.payment_method.detached' =>
          OrganizationBillingPaymentMethodDetachedEvent.fromEnvelope(envelope),
        'organization.billing.payment_method.updated' =>
          OrganizationBillingPaymentMethodUpdatedEvent.fromEnvelope(envelope),
        'organization.billing.subscription.canceled' =>
          OrganizationBillingSubscriptionCanceledEvent.fromEnvelope(envelope),
        'organization.billing.subscription.created' =>
          OrganizationBillingSubscriptionCreatedEvent.fromEnvelope(envelope),
        'organization.billing.subscription.paused' =>
          OrganizationBillingSubscriptionPausedEvent.fromEnvelope(envelope),
        'organization.billing.subscription.resumed' =>
          OrganizationBillingSubscriptionResumedEvent.fromEnvelope(envelope),
        'organization.billing.subscription.updated' =>
          OrganizationBillingSubscriptionUpdatedEvent.fromEnvelope(envelope),
        'organization.created' => OrganizationCreatedEvent.fromEnvelope(
          envelope,
        ),
        'organization.entitlements.updated' =>
          OrganizationEntitlementsUpdatedEvent.fromEnvelope(envelope),
        'organization.invitation.accepted' =>
          OrganizationInvitationAcceptedEvent.fromEnvelope(envelope),
        'organization.invitation.created' =>
          OrganizationInvitationCreatedEvent.fromEnvelope(envelope),
        'organization.invitation.declined' =>
          OrganizationInvitationDeclinedEvent.fromEnvelope(envelope),
        'organization.invitation.deleted' =>
          OrganizationInvitationDeletedEvent.fromEnvelope(envelope),
        'organization.invitation.expired' =>
          OrganizationInvitationExpiredEvent.fromEnvelope(envelope),
        'organization.invitation.revoked' =>
          OrganizationInvitationRevokedEvent.fromEnvelope(envelope),
        'organization.member.created' =>
          OrganizationMemberCreatedEvent.fromEnvelope(envelope),
        'organization.member.deleted' =>
          OrganizationMemberDeletedEvent.fromEnvelope(envelope),
        'organization.member.updated' =>
          OrganizationMemberUpdatedEvent.fromEnvelope(envelope),
        'organization.publishable_key.created' =>
          OrganizationPublishableKeyCreatedEvent.fromEnvelope(envelope),
        'organization.publishable_key.revoked' =>
          OrganizationPublishableKeyRevokedEvent.fromEnvelope(envelope),
        'organization.publishable_key.updated' =>
          OrganizationPublishableKeyUpdatedEvent.fromEnvelope(envelope),
        'organization.secret_key.created' =>
          OrganizationSecretKeyCreatedEvent.fromEnvelope(envelope),
        'organization.secret_key.revoked' =>
          OrganizationSecretKeyRevokedEvent.fromEnvelope(envelope),
        'organization.secret_key.updated' =>
          OrganizationSecretKeyUpdatedEvent.fromEnvelope(envelope),
        'organization.settings.updated' =>
          OrganizationSettingsUpdatedEvent.fromEnvelope(envelope),
        'organization.updated' => OrganizationUpdatedEvent.fromEnvelope(
          envelope,
        ),
        'organization.webhook_endpoint.created' =>
          OrganizationWebhookEndpointCreatedEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.deleted' =>
          OrganizationWebhookEndpointDeletedEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.disabled' =>
          OrganizationWebhookEndpointDisabledEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.enabled' =>
          OrganizationWebhookEndpointEnabledEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.failing' =>
          OrganizationWebhookEndpointFailingEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.recovered' =>
          OrganizationWebhookEndpointRecoveredEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.secret_rotated' =>
          OrganizationWebhookEndpointSecretRotatedEvent.fromEnvelope(envelope),
        'organization.webhook_endpoint.updated' =>
          OrganizationWebhookEndpointUpdatedEvent.fromEnvelope(envelope),
        'zone.created' => ZoneCreatedEvent.fromEnvelope(envelope),
        'zone.deleted' => ZoneDeletedEvent.fromEnvelope(envelope),
        'zone.published' => ZonePublishedEvent.fromEnvelope(envelope),
        'zone.unpublished' => ZoneUnpublishedEvent.fromEnvelope(envelope),
        'zone.updated' => ZoneUpdatedEvent.fromEnvelope(envelope),
        _ => null,
      };
      if (typed != null) return typed;
    } on core.FormatException {
      // A payload this build's types do not read is delivered as unknown.
    }
    return UnknownWebhookEvent(envelope: envelope);
  }

  static admin_schema.WebhookEvent _envelope(core.Object? json) {
    final map = wire.object(json);
    try {
      return admin_schema.WebhookEvent.fromJson(map);
    } on core.FormatException {
      // The object this build's types do not read is held as it arrived.
      final data = wire.field(map, 'data', wire.object);
      return admin_schema.WebhookEvent(
        id: wire.field(map, 'id', wire.string),
        type: wire.field(map, 'type', admin_schema.WebhookEventType.fromJson),
        api_version: wire.field(map, 'api_version', wire.string),
        created_at: wire.field(map, 'created_at', wire.dateTime),
        organization_id: wire.field(map, 'organization_id', wire.string),
        task: wire.field(map, 'task', wire.string),
        related_object: wire.field(
          map,
          'related_object',
          admin_schema.WebhookEventRelatedObject.fromJson,
        ),
        data: admin_schema.WebhookEventData(
          object: admin_schema.UnknownWebhookEventObject(
            wire.field(data, 'object', wire.object),
          ),
          previous_attributes: wire.fieldOrNull(
            data,
            'previous_attributes',
            wire.openMap,
          ),
        ),
        request: wire.fieldOrNull(
          map,
          'request',
          admin_schema.WebhookEventRequest.fromJson,
        ),
        actor: wire.field(
          map,
          'actor',
          admin_schema.WebhookEventActor.fromJson,
        ),
      );
    }
  }

  /// The event as it was delivered, the envelope's JSON object.
  core.Map<core.String, core.Object?> toJson() => envelope.toJson();

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEvent &&
          other.runtimeType == runtimeType &&
          other.envelope == envelope);

  @core.override
  core.int get hashCode => core.Object.hash(runtimeType, envelope);
}
