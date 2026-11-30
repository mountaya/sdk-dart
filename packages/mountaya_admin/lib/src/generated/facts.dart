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

import 'package:mountaya_client/src/transport/contracts/operation_declaration.dart';

import '../../admin_schema.dart' as admin_schema;
import 'accessors/admin_billing.dart';
import 'accessors/admin_invitations.dart';
import 'accessors/admin_keys.dart';
import 'accessors/admin_members.dart';
import 'accessors/admin_organizations.dart';
import 'accessors/admin_sessions.dart';
import 'accessors/admin_users.dart';
import 'accessors/admin_webhooks.dart';
import 'webhooks/collection_created_event.dart';
import 'webhooks/collection_deleted_event.dart';
import 'webhooks/collection_itinerary_added_event.dart';
import 'webhooks/collection_itinerary_moved_event.dart';
import 'webhooks/collection_itinerary_removed_event.dart';
import 'webhooks/collection_share_link_created_event.dart';
import 'webhooks/collection_share_link_deleted_event.dart';
import 'webhooks/collection_share_link_rotated_event.dart';
import 'webhooks/collection_updated_event.dart';
import 'webhooks/collection_zone_added_event.dart';
import 'webhooks/collection_zone_removed_event.dart';
import 'webhooks/itinerary_created_event.dart';
import 'webhooks/itinerary_deleted_event.dart';
import 'webhooks/itinerary_published_event.dart';
import 'webhooks/itinerary_segment_converted_event.dart';
import 'webhooks/itinerary_segment_created_event.dart';
import 'webhooks/itinerary_segment_deleted_event.dart';
import 'webhooks/itinerary_segment_group_created_event.dart';
import 'webhooks/itinerary_segment_group_deleted_event.dart';
import 'webhooks/itinerary_segment_group_updated_event.dart';
import 'webhooks/itinerary_segment_merged_event.dart';
import 'webhooks/itinerary_segment_split_event.dart';
import 'webhooks/itinerary_segment_updated_event.dart';
import 'webhooks/itinerary_share_link_created_event.dart';
import 'webhooks/itinerary_share_link_deleted_event.dart';
import 'webhooks/itinerary_share_link_rotated_event.dart';
import 'webhooks/itinerary_unpublished_event.dart';
import 'webhooks/itinerary_updated_event.dart';
import 'webhooks/itinerary_waypoint_created_event.dart';
import 'webhooks/itinerary_waypoint_deleted_event.dart';
import 'webhooks/itinerary_waypoint_updated_event.dart';
import 'webhooks/organization_ai_provider_config_created_event.dart';
import 'webhooks/organization_ai_provider_config_deleted_event.dart';
import 'webhooks/organization_ai_provider_config_updated_event.dart';
import 'webhooks/organization_billing_info_updated_event.dart';
import 'webhooks/organization_billing_invoice_paid_event.dart';
import 'webhooks/organization_billing_invoice_payment_action_required_event.dart';
import 'webhooks/organization_billing_invoice_payment_failed_event.dart';
import 'webhooks/organization_billing_payment_method_attached_event.dart';
import 'webhooks/organization_billing_payment_method_detached_event.dart';
import 'webhooks/organization_billing_payment_method_updated_event.dart';
import 'webhooks/organization_billing_subscription_canceled_event.dart';
import 'webhooks/organization_billing_subscription_created_event.dart';
import 'webhooks/organization_billing_subscription_paused_event.dart';
import 'webhooks/organization_billing_subscription_resumed_event.dart';
import 'webhooks/organization_billing_subscription_updated_event.dart';
import 'webhooks/organization_created_event.dart';
import 'webhooks/organization_entitlements_updated_event.dart';
import 'webhooks/organization_invitation_accepted_event.dart';
import 'webhooks/organization_invitation_created_event.dart';
import 'webhooks/organization_invitation_declined_event.dart';
import 'webhooks/organization_invitation_deleted_event.dart';
import 'webhooks/organization_invitation_expired_event.dart';
import 'webhooks/organization_invitation_revoked_event.dart';
import 'webhooks/organization_member_created_event.dart';
import 'webhooks/organization_member_deleted_event.dart';
import 'webhooks/organization_member_updated_event.dart';
import 'webhooks/organization_publishable_key_created_event.dart';
import 'webhooks/organization_publishable_key_revoked_event.dart';
import 'webhooks/organization_publishable_key_updated_event.dart';
import 'webhooks/organization_secret_key_created_event.dart';
import 'webhooks/organization_secret_key_revoked_event.dart';
import 'webhooks/organization_secret_key_updated_event.dart';
import 'webhooks/organization_settings_updated_event.dart';
import 'webhooks/organization_updated_event.dart';
import 'webhooks/organization_webhook_endpoint_created_event.dart';
import 'webhooks/organization_webhook_endpoint_deleted_event.dart';
import 'webhooks/organization_webhook_endpoint_disabled_event.dart';
import 'webhooks/organization_webhook_endpoint_enabled_event.dart';
import 'webhooks/organization_webhook_endpoint_failing_event.dart';
import 'webhooks/organization_webhook_endpoint_recovered_event.dart';
import 'webhooks/organization_webhook_endpoint_secret_rotated_event.dart';
import 'webhooks/organization_webhook_endpoint_updated_event.dart';
import 'webhooks/zone_created_event.dart';
import 'webhooks/zone_deleted_event.dart';
import 'webhooks/zone_published_event.dart';
import 'webhooks/zone_unpublished_event.dart';
import 'webhooks/zone_updated_event.dart';

/// Every REST operation's declaration the admin unit prints, in the model's
/// order.
const core.List<OperationDeclaration> restOperations = [
  deleteMyInvitationDeclaration,
  deleteOrganizationAiProviderConfigDeclaration,
  deleteOrganizationBillingPaymentMethodDeclaration,
  deleteOrganizationBillingSubscriptionDeclaration,
  deleteOrganizationInvitationDeclaration,
  deleteOrganizationMemberDeclaration,
  deleteOrganizationPublishableKeyDeclaration,
  deleteOrganizationWebhookEndpointDeclaration,
  getAiProvidersDeclaration,
  getBillingProductsDeclaration,
  getMyInvitationsDeclaration,
  getMyOrganizationNotificationPreferencesDeclaration,
  getMyOrganizationsDeclaration,
  getMyPreferencesDeclaration,
  getOrganizationDeclaration,
  getOrganizationAiProviderConfigDeclaration,
  getOrganizationBillingInfoDeclaration,
  getOrganizationBillingInvoicesDeclaration,
  getOrganizationBillingPaymentMethodsDeclaration,
  getOrganizationBillingPromotionCodeDeclaration,
  getOrganizationBillingSubscriptionDeclaration,
  getOrganizationInvitationDeclaration,
  getOrganizationInvitationsDeclaration,
  getOrganizationMembersDeclaration,
  getOrganizationPublishableKeyDeclaration,
  getOrganizationPublishableKeysDeclaration,
  getOrganizationSettingsDeclaration,
  getOrganizationUsageDataDeclaration,
  getOrganizationUsageTilesDeclaration,
  getOrganizationWebhookDeliveriesDeclaration,
  getOrganizationWebhookDeliveryDeclaration,
  getOrganizationWebhookEndpointDeclaration,
  getOrganizationWebhookEndpointsDeclaration,
  getOrganizationWebhookEventDeclaration,
  getOrganizationWebhookEventsDeclaration,
  getOrganizationWebhookHealthDeclaration,
  getWebhookEventTypesDeclaration,
  patchMyOrganizationNotificationPreferencesDeclaration,
  patchMyPreferencesDeclaration,
  patchOrganizationDeclaration,
  patchOrganizationAiProviderConfigDeclaration,
  patchOrganizationBillingInfoDeclaration,
  patchOrganizationMemberDeclaration,
  patchOrganizationPublishableKeyDeclaration,
  patchOrganizationSettingsDeclaration,
  patchOrganizationWebhookEndpointDeclaration,
  postMyInvitationAcceptDeclaration,
  postOrganizationDeclaration,
  postOrganizationAiProviderConfigDeclaration,
  postOrganizationBillingPaymentMethodDeclaration,
  postOrganizationBillingPaymentMethodSetDefaultDeclaration,
  postOrganizationBillingPaymentMethodSetupDeclaration,
  postOrganizationBillingProvisionDeclaration,
  postOrganizationBillingSubscriptionDeclaration,
  postOrganizationInvitationDeclaration,
  postOrganizationPublishableKeyDeclaration,
  postOrganizationWebhookDeliveryDeclaration,
  postOrganizationWebhookEndpointDeclaration,
  postSessionDeclaration,
];

/// Reads the wire JSON of each type the Map Studio API answers or is sent that
/// the admin unit prints, by its name, and writes it back.
final core.Map<core.String, core.Object? Function(core.Object?)>
restRoundTrips = {
  'Address': (json) => admin_schema.Address.fromJson(json).toJson(),
  'AiCredentialField': (json) =>
      admin_schema.AiCredentialField.fromJson(json).toJson(),
  'AiProvider': (json) => admin_schema.AiProvider.fromJson(json),
  'AiProviderCatalog': (json) =>
      admin_schema.AiProviderCatalog.fromJson(json).toJson(),
  'AiProviderConfig': (json) =>
      admin_schema.AiProviderConfig.fromJson(json).toJson(),
  'AiProviderConfigCreateParams': (json) =>
      admin_schema.AiProviderConfigCreateParams.fromJson(json).toJson(),
  'AiProviderConfigEventObject': (json) =>
      admin_schema.AiProviderConfigEventObject.fromJson(json).toJson(),
  'AiProviderConfigUpdateParams': (json) =>
      admin_schema.AiProviderConfigUpdateParams.fromJson(json).toJson(),
  'AssignableOrganizationRole': (json) =>
      admin_schema.AssignableOrganizationRole.fromJson(json),
  'BillingInfo': (json) => admin_schema.BillingInfo.fromJson(json).toJson(),
  'BillingInfoEventObject': (json) =>
      admin_schema.BillingInfoEventObject.fromJson(json).toJson(),
  'BillingInfoField': (json) => admin_schema.BillingInfoField.fromJson(json),
  'BillingInfoTaxIdParams': (json) =>
      admin_schema.BillingInfoTaxIdParams.fromJson(json).toJson(),
  'BillingInfoUpdateParams': (json) =>
      admin_schema.BillingInfoUpdateParams.fromJson(json).toJson(),
  'BillingInterval': (json) => admin_schema.BillingInterval.fromJson(json),
  'BillingPricing': (json) =>
      admin_schema.BillingPricing.fromJson(json).toJson(),
  'BillingProduct': (json) =>
      admin_schema.BillingProduct.fromJson(json).toJson(),
  'BillingUnitKind': (json) => admin_schema.BillingUnitKind.fromJson(json),
  'Capability': (json) => admin_schema.Capability.fromJson(json),
  'CollectionEventObject': (json) =>
      admin_schema.CollectionEventObject.fromJson(json).toJson(),
  'CollectionItineraryEventObject': (json) =>
      admin_schema.CollectionItineraryEventObject.fromJson(json).toJson(),
  'CollectionShareLinkEventObject': (json) =>
      admin_schema.CollectionShareLinkEventObject.fromJson(json).toJson(),
  'CollectionZoneEventObject': (json) =>
      admin_schema.CollectionZoneEventObject.fromJson(json).toJson(),
  'Invoice': (json) => admin_schema.Invoice.fromJson(json).toJson(),
  'InvoiceEventObject': (json) =>
      admin_schema.InvoiceEventObject.fromJson(json).toJson(),
  'InvoiceStatus': (json) => admin_schema.InvoiceStatus.fromJson(json),
  'ItineraryEventObject': (json) =>
      admin_schema.ItineraryEventObject.fromJson(json).toJson(),
  'ItineraryOrigin': (json) => admin_schema.ItineraryOrigin.fromJson(json),
  'ItinerarySegmentEventObject': (json) =>
      admin_schema.ItinerarySegmentEventObject.fromJson(json).toJson(),
  'ItinerarySegmentGroupEventObject': (json) =>
      admin_schema.ItinerarySegmentGroupEventObject.fromJson(json).toJson(),
  'ItineraryShareLinkEventObject': (json) =>
      admin_schema.ItineraryShareLinkEventObject.fromJson(json).toJson(),
  'ItineraryWaypointEventObject': (json) =>
      admin_schema.ItineraryWaypointEventObject.fromJson(json).toJson(),
  'Membership': (json) => admin_schema.Membership.fromJson(json).toJson(),
  'MeterDimension': (json) => admin_schema.MeterDimension.fromJson(json),
  'NotificationPreference': (json) =>
      admin_schema.NotificationPreference.fromJson(json).toJson(),
  'NotificationPreferenceUpdate': (json) =>
      admin_schema.NotificationPreferenceUpdate.fromJson(json).toJson(),
  'NotificationPreferences': (json) =>
      admin_schema.NotificationPreferences.fromJson(json).toJson(),
  'NotificationPreferencesUpdateParams': (json) =>
      admin_schema.NotificationPreferencesUpdateParams.fromJson(json).toJson(),
  'NotificationType': (json) => admin_schema.NotificationType.fromJson(json),
  'OrganizationBillingPaymentMethodParams': (json) =>
      admin_schema.OrganizationBillingPaymentMethodParams.fromJson(
        json,
      ).toJson(),
  'OrganizationBillingProvisionParams': (json) =>
      admin_schema.OrganizationBillingProvisionParams.fromJson(json).toJson(),
  'OrganizationCreateParams': (json) =>
      admin_schema.OrganizationCreateParams.fromJson(json).toJson(),
  'OrganizationEntitlementsEventObject': (json) =>
      admin_schema.OrganizationEntitlementsEventObject.fromJson(json).toJson(),
  'OrganizationEventObject': (json) =>
      admin_schema.OrganizationEventObject.fromJson(json).toJson(),
  'OrganizationInvitation': (json) =>
      admin_schema.OrganizationInvitation.fromJson(json).toJson(),
  'OrganizationInvitationCreateParams': (json) =>
      admin_schema.OrganizationInvitationCreateParams.fromJson(json).toJson(),
  'OrganizationInvitationEventObject': (json) =>
      admin_schema.OrganizationInvitationEventObject.fromJson(json).toJson(),
  'OrganizationMember': (json) =>
      admin_schema.OrganizationMember.fromJson(json).toJson(),
  'OrganizationMemberDeletionReason': (json) =>
      admin_schema.OrganizationMemberDeletionReason.fromJson(json),
  'OrganizationMemberEventObject': (json) =>
      admin_schema.OrganizationMemberEventObject.fromJson(json).toJson(),
  'OrganizationMemberUpdateParams': (json) =>
      admin_schema.OrganizationMemberUpdateParams.fromJson(json).toJson(),
  'OrganizationSettingsEventObject': (json) =>
      admin_schema.OrganizationSettingsEventObject.fromJson(json).toJson(),
  'OrganizationSettingsPatchParams': (json) =>
      admin_schema.OrganizationSettingsPatchParams.fromJson(json).toJson(),
  'OrganizationSubscription': (json) =>
      admin_schema.OrganizationSubscription.fromJson(json).toJson(),
  'OrganizationSubscriptionEventObject': (json) =>
      admin_schema.OrganizationSubscriptionEventObject.fromJson(json).toJson(),
  'OrganizationSubscriptionItem': (json) =>
      admin_schema.OrganizationSubscriptionItem.fromJson(json).toJson(),
  'OrganizationSubscriptionSummary': (json) =>
      admin_schema.OrganizationSubscriptionSummary.fromJson(json).toJson(),
  'OrganizationUpdateParams': (json) =>
      admin_schema.OrganizationUpdateParams.fromJson(json).toJson(),
  'PaymentMethod': (json) => admin_schema.PaymentMethod.fromJson(json).toJson(),
  'PaymentMethodCard': (json) =>
      admin_schema.PaymentMethodCard.fromJson(json).toJson(),
  'PaymentMethodEventObject': (json) =>
      admin_schema.PaymentMethodEventObject.fromJson(json).toJson(),
  'PaymentMethodSepaDebit': (json) =>
      admin_schema.PaymentMethodSepaDebit.fromJson(json).toJson(),
  'Preferences': (json) => admin_schema.Preferences.fromJson(json).toJson(),
  'PreferencesUpdateParams': (json) =>
      admin_schema.PreferencesUpdateParams.fromJson(json).toJson(),
  'PromotionCodePreview': (json) =>
      admin_schema.PromotionCodePreview.fromJson(json).toJson(),
  'PublishableKey': (json) =>
      admin_schema.PublishableKey.fromJson(json).toJson(),
  'PublishableKeyCreateParams': (json) =>
      admin_schema.PublishableKeyCreateParams.fromJson(json).toJson(),
  'PublishableKeyEventObject': (json) =>
      admin_schema.PublishableKeyEventObject.fromJson(json).toJson(),
  'PublishableKeyScope': (json) =>
      admin_schema.PublishableKeyScope.fromJson(json),
  'PublishableKeyUpdateParams': (json) =>
      admin_schema.PublishableKeyUpdateParams.fromJson(json).toJson(),
  'ResponseMetadataPostOrganizationInvitation': (json) =>
      admin_schema.ResponseMetadataPostOrganizationInvitation.fromJson(
        json,
      ).toJson(),
  'SecretKeyEventObject': (json) =>
      admin_schema.SecretKeyEventObject.fromJson(json).toJson(),
  'SessionCreateParams': (json) =>
      admin_schema.SessionCreateParams.fromJson(json).toJson(),
  'SetupIntentSession': (json) =>
      admin_schema.SetupIntentSession.fromJson(json).toJson(),
  'SubscriptionCollectionMethod': (json) =>
      admin_schema.SubscriptionCollectionMethod.fromJson(json),
  'SubscriptionDiscount': (json) =>
      admin_schema.SubscriptionDiscount.fromJson(json).toJson(),
  'SubscriptionEndReason': (json) =>
      admin_schema.SubscriptionEndReason.fromJson(json),
  'SubscriptionStatus': (json) =>
      admin_schema.SubscriptionStatus.fromJson(json),
  'TaxId': (json) => admin_schema.TaxId.fromJson(json).toJson(),
  'UsageClientName': (json) => admin_schema.UsageClientName.fromJson(json),
  'UsageDataPoint': (json) =>
      admin_schema.UsageDataPoint.fromJson(json).toJson(),
  'UsageDataResourceType': (json) =>
      admin_schema.UsageDataResourceType.fromJson(json),
  'UsageDataSurface': (json) => admin_schema.UsageDataSurface.fromJson(json),
  'UsageMetric': (json) => admin_schema.UsageMetric.fromJson(json),
  'UsageStatusClass': (json) => admin_schema.UsageStatusClass.fromJson(json),
  'UsageTilePoint': (json) =>
      admin_schema.UsageTilePoint.fromJson(json).toJson(),
  'UsageTileResourceType': (json) =>
      admin_schema.UsageTileResourceType.fromJson(json),
  'UsageTileSurface': (json) => admin_schema.UsageTileSurface.fromJson(json),
  'UserInvitation': (json) =>
      admin_schema.UserInvitation.fromJson(json).toJson(),
  'WebhookAttemptOutcome': (json) =>
      admin_schema.WebhookAttemptOutcome.fromJson(json),
  'WebhookDelivery': (json) =>
      admin_schema.WebhookDelivery.fromJson(json).toJson(),
  'WebhookDeliveryAttempt': (json) =>
      admin_schema.WebhookDeliveryAttempt.fromJson(json).toJson(),
  'WebhookDeliveryCreateParams': (json) =>
      admin_schema.WebhookDeliveryCreateParams.fromJson(json).toJson(),
  'WebhookDeliveryOutcome': (json) =>
      admin_schema.WebhookDeliveryOutcome.fromJson(json),
  'WebhookDeliveryRecipient': (json) =>
      admin_schema.WebhookDeliveryRecipient.fromJson(json).toJson(),
  'WebhookDeliveryTestParams': (json) =>
      admin_schema.WebhookDeliveryTestParams.fromJson(json).toJson(),
  'WebhookDeliveryTrigger': (json) =>
      admin_schema.WebhookDeliveryTrigger.fromJson(json).toJson(),
  'WebhookDeliveryTriggerKind': (json) =>
      admin_schema.WebhookDeliveryTriggerKind.fromJson(json),
  'WebhookDeliveryWithAttempts': (json) =>
      admin_schema.WebhookDeliveryWithAttempts.fromJson(json).toJson(),
  'WebhookDestinationKind': (json) =>
      admin_schema.WebhookDestinationKind.fromJson(json),
  'WebhookEndpoint': (json) =>
      admin_schema.WebhookEndpoint.fromJson(json).toJson(),
  'WebhookEndpointCreateParams': (json) =>
      admin_schema.WebhookEndpointCreateParams.fromJson(json).toJson(),
  'WebhookEndpointDisabledReason': (json) =>
      admin_schema.WebhookEndpointDisabledReason.fromJson(json),
  'WebhookEndpointEventObject': (json) =>
      admin_schema.WebhookEndpointEventObject.fromJson(json).toJson(),
  'WebhookEndpointStatus': (json) =>
      admin_schema.WebhookEndpointStatus.fromJson(json),
  'WebhookEndpointUpdateParams': (json) =>
      admin_schema.WebhookEndpointUpdateParams.fromJson(json).toJson(),
  'WebhookEndpointWithSecret': (json) =>
      admin_schema.WebhookEndpointWithSecret.fromJson(json).toJson(),
  'WebhookEvent': (json) => admin_schema.WebhookEvent.fromJson(json).toJson(),
  'WebhookEventActor': (json) =>
      admin_schema.WebhookEventActor.fromJson(json).toJson(),
  'WebhookEventActorType': (json) =>
      admin_schema.WebhookEventActorType.fromJson(json),
  'WebhookEventCatalogEntry': (json) =>
      admin_schema.WebhookEventCatalogEntry.fromJson(json).toJson(),
  'WebhookEventData': (json) =>
      admin_schema.WebhookEventData.fromJson(json).toJson(),
  'WebhookEventObject': (json) =>
      admin_schema.WebhookEventObject.fromJson(json).toJson(),
  'WebhookEventRelatedObject': (json) =>
      admin_schema.WebhookEventRelatedObject.fromJson(json).toJson(),
  'WebhookEventRequest': (json) =>
      admin_schema.WebhookEventRequest.fromJson(json).toJson(),
  'WebhookEventType': (json) => admin_schema.WebhookEventType.fromJson(json),
  'WebhookEventWithDeliveries': (json) =>
      admin_schema.WebhookEventWithDeliveries.fromJson(json).toJson(),
  'WebhookFailureClass': (json) =>
      admin_schema.WebhookFailureClass.fromJson(json),
  'WebhookFailureKind': (json) =>
      admin_schema.WebhookFailureKind.fromJson(json),
  'WebhookHealth': (json) => admin_schema.WebhookHealth.fromJson(json).toJson(),
  'WebhookHealthDestination': (json) =>
      admin_schema.WebhookHealthDestination.fromJson(json).toJson(),
  'WebhookHealthFailure': (json) =>
      admin_schema.WebhookHealthFailure.fromJson(json).toJson(),
  'WebhookHealthFigures': (json) =>
      admin_schema.WebhookHealthFigures.fromJson(json).toJson(),
  'WebhookHealthGranularity': (json) =>
      admin_schema.WebhookHealthGranularity.fromJson(json),
  'WebhookHealthPoint': (json) =>
      admin_schema.WebhookHealthPoint.fromJson(json).toJson(),
  'WebhookHealthWindow': (json) =>
      admin_schema.WebhookHealthWindow.fromJson(json),
  'ZoneEventObject': (json) =>
      admin_schema.ZoneEventObject.fromJson(json).toJson(),
  'ResponseMetadataPostOrganizationInvitationMember': (json) =>
      admin_schema.ResponseMetadataPostOrganizationInvitationMember.fromJson(
        json,
      ).toJson(),
  'ResponseMetadataPostOrganizationInvitationInvitation': (json) =>
      admin_schema.ResponseMetadataPostOrganizationInvitationInvitation.fromJson(
        json,
      ).toJson(),
  'GetOrganizationInvitationsSort': (json) =>
      admin_schema.GetOrganizationInvitationsSort.fromJson(json),
  'GetOrganizationPublishableKeysSort': (json) =>
      admin_schema.GetOrganizationPublishableKeysSort.fromJson(json),
  'GetOrganizationMembersSort': (json) =>
      admin_schema.GetOrganizationMembersSort.fromJson(json),
};

/// The class each webhook event type is read as, by the type.
const core.Map<core.String, core.Type> webhookEventTypes = {
  'collection.created': CollectionCreatedEvent,
  'collection.deleted': CollectionDeletedEvent,
  'collection.itinerary.added': CollectionItineraryAddedEvent,
  'collection.itinerary.moved': CollectionItineraryMovedEvent,
  'collection.itinerary.removed': CollectionItineraryRemovedEvent,
  'collection.share_link.created': CollectionShareLinkCreatedEvent,
  'collection.share_link.deleted': CollectionShareLinkDeletedEvent,
  'collection.share_link.rotated': CollectionShareLinkRotatedEvent,
  'collection.updated': CollectionUpdatedEvent,
  'collection.zone.added': CollectionZoneAddedEvent,
  'collection.zone.removed': CollectionZoneRemovedEvent,
  'itinerary.created': ItineraryCreatedEvent,
  'itinerary.deleted': ItineraryDeletedEvent,
  'itinerary.published': ItineraryPublishedEvent,
  'itinerary.segment.converted': ItinerarySegmentConvertedEvent,
  'itinerary.segment.created': ItinerarySegmentCreatedEvent,
  'itinerary.segment.deleted': ItinerarySegmentDeletedEvent,
  'itinerary.segment.merged': ItinerarySegmentMergedEvent,
  'itinerary.segment.split': ItinerarySegmentSplitEvent,
  'itinerary.segment.updated': ItinerarySegmentUpdatedEvent,
  'itinerary.segment_group.created': ItinerarySegmentGroupCreatedEvent,
  'itinerary.segment_group.deleted': ItinerarySegmentGroupDeletedEvent,
  'itinerary.segment_group.updated': ItinerarySegmentGroupUpdatedEvent,
  'itinerary.share_link.created': ItineraryShareLinkCreatedEvent,
  'itinerary.share_link.deleted': ItineraryShareLinkDeletedEvent,
  'itinerary.share_link.rotated': ItineraryShareLinkRotatedEvent,
  'itinerary.unpublished': ItineraryUnpublishedEvent,
  'itinerary.updated': ItineraryUpdatedEvent,
  'itinerary.waypoint.created': ItineraryWaypointCreatedEvent,
  'itinerary.waypoint.deleted': ItineraryWaypointDeletedEvent,
  'itinerary.waypoint.updated': ItineraryWaypointUpdatedEvent,
  'organization.ai_provider_config.created':
      OrganizationAiProviderConfigCreatedEvent,
  'organization.ai_provider_config.deleted':
      OrganizationAiProviderConfigDeletedEvent,
  'organization.ai_provider_config.updated':
      OrganizationAiProviderConfigUpdatedEvent,
  'organization.billing.info.updated': OrganizationBillingInfoUpdatedEvent,
  'organization.billing.invoice.paid': OrganizationBillingInvoicePaidEvent,
  'organization.billing.invoice.payment_action_required':
      OrganizationBillingInvoicePaymentActionRequiredEvent,
  'organization.billing.invoice.payment_failed':
      OrganizationBillingInvoicePaymentFailedEvent,
  'organization.billing.payment_method.attached':
      OrganizationBillingPaymentMethodAttachedEvent,
  'organization.billing.payment_method.detached':
      OrganizationBillingPaymentMethodDetachedEvent,
  'organization.billing.payment_method.updated':
      OrganizationBillingPaymentMethodUpdatedEvent,
  'organization.billing.subscription.canceled':
      OrganizationBillingSubscriptionCanceledEvent,
  'organization.billing.subscription.created':
      OrganizationBillingSubscriptionCreatedEvent,
  'organization.billing.subscription.paused':
      OrganizationBillingSubscriptionPausedEvent,
  'organization.billing.subscription.resumed':
      OrganizationBillingSubscriptionResumedEvent,
  'organization.billing.subscription.updated':
      OrganizationBillingSubscriptionUpdatedEvent,
  'organization.created': OrganizationCreatedEvent,
  'organization.entitlements.updated': OrganizationEntitlementsUpdatedEvent,
  'organization.invitation.accepted': OrganizationInvitationAcceptedEvent,
  'organization.invitation.created': OrganizationInvitationCreatedEvent,
  'organization.invitation.declined': OrganizationInvitationDeclinedEvent,
  'organization.invitation.deleted': OrganizationInvitationDeletedEvent,
  'organization.invitation.expired': OrganizationInvitationExpiredEvent,
  'organization.invitation.revoked': OrganizationInvitationRevokedEvent,
  'organization.member.created': OrganizationMemberCreatedEvent,
  'organization.member.deleted': OrganizationMemberDeletedEvent,
  'organization.member.updated': OrganizationMemberUpdatedEvent,
  'organization.publishable_key.created':
      OrganizationPublishableKeyCreatedEvent,
  'organization.publishable_key.revoked':
      OrganizationPublishableKeyRevokedEvent,
  'organization.publishable_key.updated':
      OrganizationPublishableKeyUpdatedEvent,
  'organization.secret_key.created': OrganizationSecretKeyCreatedEvent,
  'organization.secret_key.revoked': OrganizationSecretKeyRevokedEvent,
  'organization.secret_key.updated': OrganizationSecretKeyUpdatedEvent,
  'organization.settings.updated': OrganizationSettingsUpdatedEvent,
  'organization.updated': OrganizationUpdatedEvent,
  'organization.webhook_endpoint.created':
      OrganizationWebhookEndpointCreatedEvent,
  'organization.webhook_endpoint.deleted':
      OrganizationWebhookEndpointDeletedEvent,
  'organization.webhook_endpoint.disabled':
      OrganizationWebhookEndpointDisabledEvent,
  'organization.webhook_endpoint.enabled':
      OrganizationWebhookEndpointEnabledEvent,
  'organization.webhook_endpoint.failing':
      OrganizationWebhookEndpointFailingEvent,
  'organization.webhook_endpoint.recovered':
      OrganizationWebhookEndpointRecoveredEvent,
  'organization.webhook_endpoint.secret_rotated':
      OrganizationWebhookEndpointSecretRotatedEvent,
  'organization.webhook_endpoint.updated':
      OrganizationWebhookEndpointUpdatedEvent,
  'zone.created': ZoneCreatedEvent,
  'zone.deleted': ZoneDeletedEvent,
  'zone.published': ZonePublishedEvent,
  'zone.unpublished': ZoneUnpublishedEvent,
  'zone.updated': ZoneUpdatedEvent,
};
