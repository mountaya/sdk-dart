// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'organization_billing_subscription_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.billing.subscription.updated`: A Data API subscription
/// changed.
///
/// An organization's Data API subscription changed: an end was scheduled or
/// taken back, its status moved, or a new period began.
///
/// `data.object` is an `OrganizationSubscriptionEventObject`.
/// `data.previous_attributes` carries the former value of each of `status`,
/// `cancel_at_period_end` and `current_period_end_at` that changed.
///
/// Recorded by:
/// - `organization.billing.subscription.run`, triggered by
///   `postOrganizationBillingSubscription`. When an end scheduled for the
///   subscription is taken back.
/// - `organization.billing.subscription.cancel`, triggered by
///   `deleteOrganizationBillingSubscription`. When an end is scheduled, with
///   `cancel_at_period_end` true. The end itself is
///   `organization.billing.subscription.canceled`, recorded when the period
///   closes.
/// - `organization.billing.subscription.sync`, triggered by the payment
///   provider's report. When its status, its scheduled end or its period
///   changes.
final class OrganizationBillingSubscriptionUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationBillingSubscriptionUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `OrganizationSubscriptionEventObject`, and the former value of each field
  /// its change moved.
  final WebhookEventPayloadData<
    admin_schema.OrganizationSubscriptionEventObject,
    OrganizationBillingSubscriptionUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `OrganizationSubscriptionEventObject`. It throws a `FormatException`
  /// where its previous attributes do not read.
  static OrganizationBillingSubscriptionUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationSubscriptionEventObject) {
      return null;
    }
    return OrganizationBillingSubscriptionUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationBillingSubscriptionUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
