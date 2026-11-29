// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// A webhook event type: the path of the resource the event is about, each
/// segment's hyphens written as underscores, then what happened to it, in the
/// past tense. Everything before the last dot is the type's family, the kind of
/// object `data.object` holds, which `related_object.type` names too. The
/// members are the public types: each is an entry of this document's
/// `webhooks`, which describes its payload, and `getWebhookEventTypes` lists
/// them with their families.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookEventType(core.String value)
    implements core.String {
  /// An organization was created, with the user who created it as its owner.
  static const WebhookEventType organizationCreated = WebhookEventType(
    'organization.created',
  );

  /// An organization's own fields were changed, which is its name.
  static const WebhookEventType organizationUpdated = WebhookEventType(
    'organization.updated',
  );

  /// Somebody joined the organization: the owner of an organization just
  /// created, or a person accepting an invitation.
  static const WebhookEventType organizationMemberCreated = WebhookEventType(
    'organization.member.created',
  );

  /// A member's role changed: through `patchOrganizationMember`, or when
  /// ownership was handed on, which records one for each of the two members.
  static const WebhookEventType organizationMemberUpdated = WebhookEventType(
    'organization.member.updated',
  );

  /// A membership ended: the member was removed by somebody else, or left.
  /// `reason` says which.
  static const WebhookEventType organizationMemberDeleted = WebhookEventType(
    'organization.member.deleted',
  );

  /// An invitation was made.
  static const WebhookEventType organizationInvitationCreated =
      WebhookEventType('organization.invitation.created');

  /// The person invited accepted the invitation, and is a member from then on.
  static const WebhookEventType organizationInvitationAccepted =
      WebhookEventType('organization.invitation.accepted');

  /// The person invited declined the invitation.
  static const WebhookEventType organizationInvitationDeclined =
      WebhookEventType('organization.invitation.declined');

  /// A member withdrew an invitation still waiting for an answer.
  static const WebhookEventType organizationInvitationRevoked =
      WebhookEventType('organization.invitation.revoked');

  /// An invitation lapsed unanswered thirty days after it was made, and was
  /// cleared away.
  static const WebhookEventType organizationInvitationExpired =
      WebhookEventType('organization.invitation.expired');

  /// An invitation was cleared because the person it names joined the
  /// organization through another invitation.
  static const WebhookEventType organizationInvitationDeleted =
      WebhookEventType('organization.invitation.deleted');

  /// A collection was created.
  static const WebhookEventType collectionCreated = WebhookEventType(
    'collection.created',
  );

  /// A collection's own fields were changed.
  static const WebhookEventType collectionUpdated = WebhookEventType(
    'collection.updated',
  );

  /// A collection was deleted. What it held and its share link go with it, and
  /// record no event of their own.
  static const WebhookEventType collectionDeleted = WebhookEventType(
    'collection.deleted',
  );

  /// An itinerary the collection did not hold was added to it.
  static const WebhookEventType collectionItineraryAdded = WebhookEventType(
    'collection.itinerary.added',
  );

  /// An itinerary left a collection: it was removed from it, or the itinerary
  /// was deleted.
  static const WebhookEventType collectionItineraryRemoved = WebhookEventType(
    'collection.itinerary.removed',
  );

  /// An itinerary moved to another position in a collection.
  static const WebhookEventType collectionItineraryMoved = WebhookEventType(
    'collection.itinerary.moved',
  );

  /// A zone the collection did not hold was added to it.
  static const WebhookEventType collectionZoneAdded = WebhookEventType(
    'collection.zone.added',
  );

  /// A zone left a collection: it was removed from it, or the zone was deleted.
  static const WebhookEventType collectionZoneRemoved = WebhookEventType(
    'collection.zone.removed',
  );

  /// A collection's share link was minted, the first time it was asked for.
  static const WebhookEventType collectionShareLinkCreated = WebhookEventType(
    'collection.share_link.created',
  );

  /// A collection's share link was given a new token, which disables the old
  /// one.
  static const WebhookEventType collectionShareLinkRotated = WebhookEventType(
    'collection.share_link.rotated',
  );

  /// A collection's share link was removed, which disables its token.
  static const WebhookEventType collectionShareLinkDeleted = WebhookEventType(
    'collection.share_link.deleted',
  );

  /// An itinerary was created, imported from a file or copied. `origin` says
  /// which.
  static const WebhookEventType itineraryCreated = WebhookEventType(
    'itinerary.created',
  );

  /// An itinerary's own fields were written. A change to its segments, segment
  /// groups or waypoints is an event of their own.
  static const WebhookEventType itineraryUpdated = WebhookEventType(
    'itinerary.updated',
  );

  /// An itinerary was deleted, with its segments, segment groups, waypoints,
  /// publication and share link, which record no event of their own.
  static const WebhookEventType itineraryDeleted = WebhookEventType(
    'itinerary.deleted',
  );

  /// An itinerary was published: a first publication, or a republication
  /// replacing the live one.
  static const WebhookEventType itineraryPublished = WebhookEventType(
    'itinerary.published',
  );

  /// An itinerary's live publication was taken down.
  static const WebhookEventType itineraryUnpublished = WebhookEventType(
    'itinerary.unpublished',
  );

  /// A segment was appended or inserted, or made by a split as its second half.
  static const WebhookEventType itinerarySegmentCreated = WebhookEventType(
    'itinerary.segment.created',
  );

  /// A segment was changed, or re-routed to meet a neighbour whose shared point
  /// a change moved.
  static const WebhookEventType itinerarySegmentUpdated = WebhookEventType(
    'itinerary.segment.updated',
  );

  /// A segment was removed, or absorbed by the segment before it in a merge.
  static const WebhookEventType itinerarySegmentDeleted = WebhookEventType(
    'itinerary.segment.deleted',
  );

  /// A segment was merged with the one after it and now runs over both. The one
  /// absorbed records `itinerary.segment.deleted`.
  static const WebhookEventType itinerarySegmentMerged = WebhookEventType(
    'itinerary.segment.merged',
  );

  /// A segment was cut in two and is now the first half. The second half
  /// records `itinerary.segment.created`.
  static const WebhookEventType itinerarySegmentSplit = WebhookEventType(
    'itinerary.segment.split',
  );

  /// A segment was converted between routed and freehand.
  static const WebhookEventType itinerarySegmentConverted = WebhookEventType(
    'itinerary.segment.converted',
  );

  /// A segment group was created.
  static const WebhookEventType itinerarySegmentGroupCreated = WebhookEventType(
    'itinerary.segment_group.created',
  );

  /// A segment group's name, colour, speed or segments changed.
  static const WebhookEventType itinerarySegmentGroupUpdated = WebhookEventType(
    'itinerary.segment_group.updated',
  );

  /// A segment group was deleted, or dissolved because a change left it fewer
  /// than two segments. Its segments are kept.
  static const WebhookEventType itinerarySegmentGroupDeleted = WebhookEventType(
    'itinerary.segment_group.deleted',
  );

  /// A waypoint was added.
  static const WebhookEventType itineraryWaypointCreated = WebhookEventType(
    'itinerary.waypoint.created',
  );

  /// A waypoint was changed.
  static const WebhookEventType itineraryWaypointUpdated = WebhookEventType(
    'itinerary.waypoint.updated',
  );

  /// A waypoint was removed.
  static const WebhookEventType itineraryWaypointDeleted = WebhookEventType(
    'itinerary.waypoint.deleted',
  );

  /// An itinerary's share link was minted, the first time it was asked for.
  static const WebhookEventType itineraryShareLinkCreated = WebhookEventType(
    'itinerary.share_link.created',
  );

  /// An itinerary's share link was given a new token, which disables the old
  /// one.
  static const WebhookEventType itineraryShareLinkRotated = WebhookEventType(
    'itinerary.share_link.rotated',
  );

  /// An itinerary's share link was removed, which disables its token.
  static const WebhookEventType itineraryShareLinkDeleted = WebhookEventType(
    'itinerary.share_link.deleted',
  );

  /// A zone was created.
  static const WebhookEventType zoneCreated = WebhookEventType('zone.created');

  /// A zone was changed: its fields, its area or its validity window.
  static const WebhookEventType zoneUpdated = WebhookEventType('zone.updated');

  /// A zone was deleted, with its publication, which records no event of its
  /// own.
  static const WebhookEventType zoneDeleted = WebhookEventType('zone.deleted');

  /// A zone was published: a first publication, or a republication replacing
  /// the live one.
  static const WebhookEventType zonePublished = WebhookEventType(
    'zone.published',
  );

  /// A zone's live publication was taken down.
  static const WebhookEventType zoneUnpublished = WebhookEventType(
    'zone.unpublished',
  );

  /// A publishable key was created.
  static const WebhookEventType organizationPublishableKeyCreated =
      WebhookEventType('organization.publishable_key.created');

  /// A publishable key's name or scopes were written.
  static const WebhookEventType organizationPublishableKeyUpdated =
      WebhookEventType('organization.publishable_key.updated');

  /// A publishable key was revoked.
  static const WebhookEventType organizationPublishableKeyRevoked =
      WebhookEventType('organization.publishable_key.revoked');

  /// A secret key was created, signed in to Mountaya's web application.
  static const WebhookEventType organizationSecretKeyCreated = WebhookEventType(
    'organization.secret_key.created',
  );

  /// A secret key's name was written, signed in to Mountaya's web application.
  static const WebhookEventType organizationSecretKeyUpdated = WebhookEventType(
    'organization.secret_key.updated',
  );

  /// A secret key was revoked, signed in to Mountaya's web application.
  static const WebhookEventType organizationSecretKeyRevoked = WebhookEventType(
    'organization.secret_key.revoked',
  );

  /// An organization's AI provider configuration was created.
  static const WebhookEventType organizationAiProviderConfigCreated =
      WebhookEventType('organization.ai_provider_config.created');

  /// An organization's AI provider configuration was written: its model, its
  /// credential or its base URL.
  static const WebhookEventType organizationAiProviderConfigUpdated =
      WebhookEventType('organization.ai_provider_config.updated');

  /// An organization's AI provider configuration was deleted, its credential
  /// with it.
  static const WebhookEventType organizationAiProviderConfigDeleted =
      WebhookEventType('organization.ai_provider_config.deleted');

  /// An organization's Map Publishing settings were written: by a member, or by
  /// Mountaya where the organization's agreement fixes a setting.
  static const WebhookEventType organizationSettingsUpdated = WebhookEventType(
    'organization.settings.updated',
  );

  /// The capabilities or studio features an organization holds changed: its
  /// agreement with Mountaya changed, or its Data API subscription started or
  /// ended.
  static const WebhookEventType organizationEntitlementsUpdated =
      WebhookEventType('organization.entitlements.updated');

  /// An organization's Data API subscription was opened: by its first card, or
  /// by `postOrganizationBillingSubscription`.
  static const WebhookEventType organizationBillingSubscriptionCreated =
      WebhookEventType('organization.billing.subscription.created');

  /// An organization's Data API subscription changed: an end was scheduled or
  /// taken back, its status moved, or a new period began.
  static const WebhookEventType organizationBillingSubscriptionUpdated =
      WebhookEventType('organization.billing.subscription.updated');

  /// Collection on an organization's Data API subscription was paused.
  static const WebhookEventType organizationBillingSubscriptionPaused =
      WebhookEventType('organization.billing.subscription.paused');

  /// Collection on an organization's paused Data API subscription was resumed.
  static const WebhookEventType organizationBillingSubscriptionResumed =
      WebhookEventType('organization.billing.subscription.resumed');

  /// An organization's Data API subscription ended, at the end of its period or
  /// because it could not be paid.
  static const WebhookEventType organizationBillingSubscriptionCanceled =
      WebhookEventType('organization.billing.subscription.canceled');

  /// An invoice addressed to the organization was paid.
  static const WebhookEventType organizationBillingInvoicePaid =
      WebhookEventType('organization.billing.invoice.paid');

  /// A payment of an invoice addressed to the organization failed. The payment
  /// provider tries again on its own schedule.
  static const WebhookEventType organizationBillingInvoicePaymentFailed =
      WebhookEventType('organization.billing.invoice.payment_failed');

  /// A payment of an invoice addressed to the organization needs the payer to
  /// confirm it, as a card's own authentication asks.
  static const WebhookEventType
  organizationBillingInvoicePaymentActionRequired = WebhookEventType(
    'organization.billing.invoice.payment_action_required',
  );

  /// A payment method was saved to the organization.
  static const WebhookEventType organizationBillingPaymentMethodAttached =
      WebhookEventType('organization.billing.payment_method.attached');

  /// Which payment method the organization is charged on changed: one records
  /// it for the new default and one for the former.
  static const WebhookEventType organizationBillingPaymentMethodUpdated =
      WebhookEventType('organization.billing.payment_method.updated');

  /// A payment method was removed from the organization.
  static const WebhookEventType organizationBillingPaymentMethodDetached =
      WebhookEventType('organization.billing.payment_method.detached');

  /// What the organization's invoices are addressed to was written.
  static const WebhookEventType organizationBillingInfoUpdated =
      WebhookEventType('organization.billing.info.updated');

  /// A webhook endpoint was created.
  static const WebhookEventType organizationWebhookEndpointCreated =
      WebhookEventType('organization.webhook_endpoint.created');

  /// A webhook endpoint's URL, description or event types were written.
  static const WebhookEventType organizationWebhookEndpointUpdated =
      WebhookEventType('organization.webhook_endpoint.updated');

  /// A webhook endpoint was deleted, and nothing is delivered to it from then
  /// on.
  static const WebhookEventType organizationWebhookEndpointDeleted =
      WebhookEventType('organization.webhook_endpoint.deleted');

  /// A disabled webhook endpoint was enabled again.
  static const WebhookEventType organizationWebhookEndpointEnabled =
      WebhookEventType('organization.webhook_endpoint.enabled');

  /// A webhook endpoint was disabled: by a member, or by Mountaya after 72
  /// hours of failed deliveries. `disabled_reason` says which.
  static const WebhookEventType organizationWebhookEndpointDisabled =
      WebhookEventType('organization.webhook_endpoint.disabled');

  /// Every delivery to a webhook endpoint has failed for 24 hours. Mountaya
  /// disables it at 72 hours unless one succeeds.
  static const WebhookEventType organizationWebhookEndpointFailing =
      WebhookEventType('organization.webhook_endpoint.failing');

  /// A delivery succeeded to a webhook endpoint reported failing: its run of
  /// failed deliveries is over.
  static const WebhookEventType organizationWebhookEndpointRecovered =
      WebhookEventType('organization.webhook_endpoint.recovered');

  /// A webhook endpoint's signing secret was replaced, signed in to Mountaya's
  /// web application. Both secrets sign deliveries for up to 7 days.
  static const WebhookEventType organizationWebhookEndpointSecretRotated =
      WebhookEventType('organization.webhook_endpoint.secret_rotated');

  /// Reads a `WebhookEventType` from its wire value, which may be one this
  /// build has never seen.
  static WebhookEventType fromJson(core.Object? json) =>
      WebhookEventType(wire.string(json));
}
