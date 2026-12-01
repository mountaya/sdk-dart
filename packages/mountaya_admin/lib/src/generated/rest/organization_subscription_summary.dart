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

import 'organization_subscription.dart';

/// An organization's subscription, as the billing operations report it. `api`
/// is the metered Data API subscription, billed by the month on the Data API
/// requests the organization makes, and the one subscription an operation in
/// this contract opens: the organization's first saved card opens it, unless
/// the customer, or that card, still owes an invoice, which is the `402` and
/// opens nothing, and the organization holds `data` while it is in force.
/// Opening billing opens nothing, so an organization has no summary at all
/// until its first card has opened that subscription. One that has ended is
/// still reported, with the status it ended on. What an organization's
/// agreement with Mountaya grants, Map Studio, Map Publishing, the Tile API,
/// Embedded Studio and White label, is not a subscription and is never reported
/// here.
final class OrganizationSubscriptionSummary {
  /// Creates an `OrganizationSubscriptionSummary` from the properties it is
  /// given.
  const OrganizationSubscriptionSummary({this.api, this.has_payment_method});

  /// The metered Data API subscription. It carries the Data API line, which
  /// bills the requests the organization makes, the MCP server's included, at
  /// the end of each billing period, the calendar month in UTC, from the 1st to
  /// its last day. A line's price says nothing a client should read a product
  /// from: `organization_capabilities` on `getMyOrganizations` says which
  /// products the organization holds. An organization that has never held one,
  /// as before its first card opens it, gets no summary at all rather than a
  /// summary without it. It is also where a Data API subscription Mountaya
  /// arranged separately for the organization is reported, which no operation
  /// in this contract opens: only such a one is read on a trial, billed by
  /// invoice, or with a line on the `tiles` dimension.
  final OrganizationSubscription? api;

  /// Whether the organization has a default payment method, which is what the
  /// metered use of the Data API needs: a key's Data API request answers `402`
  /// while the subscription is in force and no payment method is on file. It is
  /// what lets a client ask for a card before that happens. It says nothing
  /// about the subscription beside it: a default payment method can be on file
  /// while no subscription is in force, as when one has ended, and a card saved
  /// without becoming the default leaves it false. Present whenever a summary
  /// is returned. An organization that has never held a subscription gets no
  /// summary at all, whether or not it has saved a card:
  /// `getOrganizationBillingPaymentMethods` is the read for that.
  final core.bool? has_payment_method;

  /// Reads an `OrganizationSubscriptionSummary` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationSubscriptionSummary fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSubscriptionSummary(
      api: wire.fieldOrNull(map, 'api', OrganizationSubscription.fromJson),
      has_payment_method: wire.fieldOrNull(
        map,
        'has_payment_method',
        wire.boolean,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'api': ?api?.toJson(),
    'has_payment_method': ?has_payment_method,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSubscriptionSummary &&
          other.api == api &&
          other.has_payment_method == has_payment_method);

  @core.override
  core.int get hashCode => core.Object.hashAll([api, has_payment_method]);
}
