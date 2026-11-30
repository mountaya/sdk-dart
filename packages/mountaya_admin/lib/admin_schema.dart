// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

/// Every type the Map Studio API sends or receives that only the admin unit
/// reaches, named as the contract names it: the types of its operations and of
/// the webhook events.
///
/// The core's are `package:mountaya_client/rest_schema.dart`'s.
///
/// Import it under a prefix, `import 'package:mountaya_admin/admin_schema.dart'
/// as admin_schema;`, and name a type `admin_schema.<Type>`: many names exist
/// on more than one surface, not always with one shape, and some would shadow a
/// name `dart:core` publishes in every file that imported them bare.
library;

export 'src/generated/rest/address.dart' show Address;
export 'src/generated/rest/ai_credential_field.dart' show AiCredentialField;
export 'src/generated/rest/ai_provider.dart' show AiProvider;
export 'src/generated/rest/ai_provider_catalog.dart' show AiProviderCatalog;
export 'src/generated/rest/ai_provider_config.dart' show AiProviderConfig;
export 'src/generated/rest/ai_provider_config_create_params.dart'
    show AiProviderConfigCreateParams;
export 'src/generated/rest/ai_provider_config_event_object.dart'
    show AiProviderConfigEventObject;
export 'src/generated/rest/ai_provider_config_update_params.dart'
    show AiProviderConfigUpdateParams;
export 'src/generated/rest/assignable_organization_role.dart'
    show AssignableOrganizationRole;
export 'src/generated/rest/billing_info.dart' show BillingInfo;
export 'src/generated/rest/billing_info_event_object.dart'
    show BillingInfoEventObject;
export 'src/generated/rest/billing_info_field.dart' show BillingInfoField;
export 'src/generated/rest/billing_info_tax_id_params.dart'
    show BillingInfoTaxIdParams;
export 'src/generated/rest/billing_info_update_params.dart'
    show BillingInfoUpdateParams;
export 'src/generated/rest/billing_interval.dart' show BillingInterval;
export 'src/generated/rest/billing_pricing.dart' show BillingPricing;
export 'src/generated/rest/billing_product.dart' show BillingProduct;
export 'src/generated/rest/billing_unit_kind.dart' show BillingUnitKind;
export 'src/generated/rest/capability.dart' show Capability;
export 'src/generated/rest/collection_event_object.dart'
    show CollectionEventObject;
export 'src/generated/rest/collection_itinerary_event_object.dart'
    show CollectionItineraryEventObject;
export 'src/generated/rest/collection_share_link_event_object.dart'
    show CollectionShareLinkEventObject;
export 'src/generated/rest/collection_zone_event_object.dart'
    show CollectionZoneEventObject;
export 'src/generated/rest/get_my_invitations_query.dart'
    show GetMyInvitationsQuery;
export 'src/generated/rest/get_my_organizations_query.dart'
    show GetMyOrganizationsQuery;
export 'src/generated/rest/get_organization_billing_invoices_query.dart'
    show GetOrganizationBillingInvoicesQuery;
export 'src/generated/rest/get_organization_billing_payment_methods_query.dart'
    show GetOrganizationBillingPaymentMethodsQuery;
export 'src/generated/rest/get_organization_invitations_query.dart'
    show GetOrganizationInvitationsQuery;
export 'src/generated/rest/get_organization_invitations_sort.dart'
    show GetOrganizationInvitationsSort;
export 'src/generated/rest/get_organization_members_query.dart'
    show GetOrganizationMembersQuery;
export 'src/generated/rest/get_organization_members_sort.dart'
    show GetOrganizationMembersSort;
export 'src/generated/rest/get_organization_publishable_keys_query.dart'
    show GetOrganizationPublishableKeysQuery;
export 'src/generated/rest/get_organization_publishable_keys_sort.dart'
    show GetOrganizationPublishableKeysSort;
export 'src/generated/rest/get_organization_usage_data_query.dart'
    show GetOrganizationUsageDataQuery;
export 'src/generated/rest/get_organization_usage_tiles_query.dart'
    show GetOrganizationUsageTilesQuery;
export 'src/generated/rest/get_organization_webhook_deliveries_query.dart'
    show GetOrganizationWebhookDeliveriesQuery;
export 'src/generated/rest/get_organization_webhook_endpoints_query.dart'
    show GetOrganizationWebhookEndpointsQuery;
export 'src/generated/rest/get_organization_webhook_events_query.dart'
    show GetOrganizationWebhookEventsQuery;
export 'src/generated/rest/get_organization_webhook_health_query.dart'
    show GetOrganizationWebhookHealthQuery;
export 'src/generated/rest/invoice.dart' show Invoice;
export 'src/generated/rest/invoice_event_object.dart' show InvoiceEventObject;
export 'src/generated/rest/invoice_status.dart' show InvoiceStatus;
export 'src/generated/rest/itinerary_event_object.dart'
    show ItineraryEventObject;
export 'src/generated/rest/itinerary_origin.dart' show ItineraryOrigin;
export 'src/generated/rest/itinerary_segment_event_object.dart'
    show ItinerarySegmentEventObject;
export 'src/generated/rest/itinerary_segment_group_event_object.dart'
    show ItinerarySegmentGroupEventObject;
export 'src/generated/rest/itinerary_share_link_event_object.dart'
    show ItineraryShareLinkEventObject;
export 'src/generated/rest/itinerary_waypoint_event_object.dart'
    show ItineraryWaypointEventObject;
export 'src/generated/rest/membership.dart' show Membership;
export 'src/generated/rest/meter_dimension.dart' show MeterDimension;
export 'src/generated/rest/notification_preference.dart'
    show NotificationPreference;
export 'src/generated/rest/notification_preference_update.dart'
    show NotificationPreferenceUpdate;
export 'src/generated/rest/notification_preferences.dart'
    show NotificationPreferences;
export 'src/generated/rest/notification_preferences_update_params.dart'
    show NotificationPreferencesUpdateParams;
export 'src/generated/rest/notification_type.dart' show NotificationType;
export 'src/generated/rest/organization_billing_payment_method_params.dart'
    show OrganizationBillingPaymentMethodParams;
export 'src/generated/rest/organization_billing_provision_params.dart'
    show OrganizationBillingProvisionParams;
export 'src/generated/rest/organization_create_params.dart'
    show OrganizationCreateParams;
export 'src/generated/rest/organization_entitlements_event_object.dart'
    show OrganizationEntitlementsEventObject;
export 'src/generated/rest/organization_event_object.dart'
    show OrganizationEventObject;
export 'src/generated/rest/organization_invitation.dart'
    show OrganizationInvitation;
export 'src/generated/rest/organization_invitation_create_params.dart'
    show OrganizationInvitationCreateParams;
export 'src/generated/rest/organization_invitation_event_object.dart'
    show OrganizationInvitationEventObject;
export 'src/generated/rest/organization_member.dart' show OrganizationMember;
export 'src/generated/rest/organization_member_deletion_reason.dart'
    show OrganizationMemberDeletionReason;
export 'src/generated/rest/organization_member_event_object.dart'
    show OrganizationMemberEventObject;
export 'src/generated/rest/organization_member_update_params.dart'
    show OrganizationMemberUpdateParams;
export 'src/generated/rest/organization_settings_event_object.dart'
    show OrganizationSettingsEventObject;
export 'src/generated/rest/organization_settings_patch_params.dart'
    show OrganizationSettingsPatchParams;
export 'src/generated/rest/organization_subscription.dart'
    show OrganizationSubscription;
export 'src/generated/rest/organization_subscription_event_object.dart'
    show OrganizationSubscriptionEventObject;
export 'src/generated/rest/organization_subscription_item.dart'
    show OrganizationSubscriptionItem;
export 'src/generated/rest/organization_subscription_summary.dart'
    show OrganizationSubscriptionSummary;
export 'src/generated/rest/organization_update_params.dart'
    show OrganizationUpdateParams;
export 'src/generated/rest/payment_method.dart' show PaymentMethod;
export 'src/generated/rest/payment_method_card.dart' show PaymentMethodCard;
export 'src/generated/rest/payment_method_event_object.dart'
    show PaymentMethodEventObject;
export 'src/generated/rest/payment_method_sepa_debit.dart'
    show PaymentMethodSepaDebit;
export 'src/generated/rest/preferences.dart' show Preferences;
export 'src/generated/rest/preferences_update_params.dart'
    show PreferencesUpdateParams;
export 'src/generated/rest/promotion_code_preview.dart'
    show PromotionCodePreview;
export 'src/generated/rest/publishable_key.dart' show PublishableKey;
export 'src/generated/rest/publishable_key_create_params.dart'
    show PublishableKeyCreateParams;
export 'src/generated/rest/publishable_key_event_object.dart'
    show PublishableKeyEventObject;
export 'src/generated/rest/publishable_key_scope.dart' show PublishableKeyScope;
export 'src/generated/rest/publishable_key_update_params.dart'
    show PublishableKeyUpdateParams;
export 'src/generated/rest/response_metadata_post_organization_invitation.dart'
    show ResponseMetadataPostOrganizationInvitation;
export 'src/generated/rest/response_metadata_post_organization_invitation_invitation.dart'
    show ResponseMetadataPostOrganizationInvitationInvitation;
export 'src/generated/rest/response_metadata_post_organization_invitation_member.dart'
    show ResponseMetadataPostOrganizationInvitationMember;
export 'src/generated/rest/secret_key_event_object.dart'
    show SecretKeyEventObject;
export 'src/generated/rest/session_create_params.dart' show SessionCreateParams;
export 'src/generated/rest/setup_intent_session.dart' show SetupIntentSession;
export 'src/generated/rest/subscription_collection_method.dart'
    show SubscriptionCollectionMethod;
export 'src/generated/rest/subscription_discount.dart'
    show SubscriptionDiscount;
export 'src/generated/rest/subscription_end_reason.dart'
    show SubscriptionEndReason;
export 'src/generated/rest/subscription_status.dart' show SubscriptionStatus;
export 'src/generated/rest/tax_id.dart' show TaxId;
export 'src/generated/rest/unknown_webhook_event_object.dart'
    show UnknownWebhookEventObject;
export 'src/generated/rest/usage_client_name.dart' show UsageClientName;
export 'src/generated/rest/usage_data_point.dart' show UsageDataPoint;
export 'src/generated/rest/usage_data_resource_type.dart'
    show UsageDataResourceType;
export 'src/generated/rest/usage_data_surface.dart' show UsageDataSurface;
export 'src/generated/rest/usage_metric.dart' show UsageMetric;
export 'src/generated/rest/usage_status_class.dart' show UsageStatusClass;
export 'src/generated/rest/usage_tile_point.dart' show UsageTilePoint;
export 'src/generated/rest/usage_tile_resource_type.dart'
    show UsageTileResourceType;
export 'src/generated/rest/usage_tile_surface.dart' show UsageTileSurface;
export 'src/generated/rest/user_invitation.dart' show UserInvitation;
export 'src/generated/rest/webhook_attempt_outcome.dart'
    show WebhookAttemptOutcome;
export 'src/generated/rest/webhook_delivery.dart' show WebhookDelivery;
export 'src/generated/rest/webhook_delivery_attempt.dart'
    show WebhookDeliveryAttempt;
export 'src/generated/rest/webhook_delivery_create_params.dart'
    show WebhookDeliveryCreateParams;
export 'src/generated/rest/webhook_delivery_outcome.dart'
    show WebhookDeliveryOutcome;
export 'src/generated/rest/webhook_delivery_recipient.dart'
    show WebhookDeliveryRecipient;
export 'src/generated/rest/webhook_delivery_test_params.dart'
    show WebhookDeliveryTestParams;
export 'src/generated/rest/webhook_delivery_trigger.dart'
    show WebhookDeliveryTrigger;
export 'src/generated/rest/webhook_delivery_trigger_kind.dart'
    show WebhookDeliveryTriggerKind;
export 'src/generated/rest/webhook_delivery_with_attempts.dart'
    show WebhookDeliveryWithAttempts;
export 'src/generated/rest/webhook_destination_kind.dart'
    show WebhookDestinationKind;
export 'src/generated/rest/webhook_endpoint.dart' show WebhookEndpoint;
export 'src/generated/rest/webhook_endpoint_create_params.dart'
    show WebhookEndpointCreateParams;
export 'src/generated/rest/webhook_endpoint_disabled_reason.dart'
    show WebhookEndpointDisabledReason;
export 'src/generated/rest/webhook_endpoint_event_object.dart'
    show WebhookEndpointEventObject;
export 'src/generated/rest/webhook_endpoint_status.dart'
    show WebhookEndpointStatus;
export 'src/generated/rest/webhook_endpoint_update_params.dart'
    show WebhookEndpointUpdateParams;
export 'src/generated/rest/webhook_endpoint_with_secret.dart'
    show WebhookEndpointWithSecret;
export 'src/generated/rest/webhook_event.dart' show WebhookEvent;
export 'src/generated/rest/webhook_event_actor.dart' show WebhookEventActor;
export 'src/generated/rest/webhook_event_actor_type.dart'
    show WebhookEventActorType;
export 'src/generated/rest/webhook_event_catalog_entry.dart'
    show WebhookEventCatalogEntry;
export 'src/generated/rest/webhook_event_data.dart' show WebhookEventData;
export 'src/generated/rest/webhook_event_object.dart' show WebhookEventObject;
export 'src/generated/rest/webhook_event_related_object.dart'
    show WebhookEventRelatedObject;
export 'src/generated/rest/webhook_event_request.dart' show WebhookEventRequest;
export 'src/generated/rest/webhook_event_type.dart' show WebhookEventType;
export 'src/generated/rest/webhook_event_with_deliveries.dart'
    show WebhookEventWithDeliveries;
export 'src/generated/rest/webhook_failure_class.dart' show WebhookFailureClass;
export 'src/generated/rest/webhook_failure_kind.dart' show WebhookFailureKind;
export 'src/generated/rest/webhook_health.dart' show WebhookHealth;
export 'src/generated/rest/webhook_health_destination.dart'
    show WebhookHealthDestination;
export 'src/generated/rest/webhook_health_failure.dart'
    show WebhookHealthFailure;
export 'src/generated/rest/webhook_health_figures.dart'
    show WebhookHealthFigures;
export 'src/generated/rest/webhook_health_granularity.dart'
    show WebhookHealthGranularity;
export 'src/generated/rest/webhook_health_point.dart' show WebhookHealthPoint;
export 'src/generated/rest/webhook_health_window.dart' show WebhookHealthWindow;
export 'src/generated/rest/zone_event_object.dart' show ZoneEventObject;
