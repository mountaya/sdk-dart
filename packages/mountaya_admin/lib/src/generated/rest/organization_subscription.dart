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

import 'organization_subscription_item.dart';
import 'subscription_collection_method.dart';
import 'subscription_discount.dart';
import 'subscription_end_reason.dart';
import 'subscription_status.dart';

/// One of an organization's subscriptions, as a client reads it: where it
/// stands, how it is paid for, what it bills, and when the current period ends.
/// It is a read: no operation writes it directly. It changes as a consequence
/// of the billing operations, for example when a card is saved.
final class OrganizationSubscription {
  /// Creates an `OrganizationSubscription` from the properties it is given.
  const OrganizationSubscription({
    required this.status,
    required this.collection_method,
    required this.currency,
    required this.items,
    required this.current_period_end_at,
    required this.cancel_at_period_end,
    required this.paused,
    required this.ended_at,
    required this.end_reason,
    this.discount,
  });

  /// Where the subscription stands. Read it with `paused` to know whether the
  /// capabilities it grants are in force: a subscription can read `active`
  /// while `paused` is true, and nothing it grants is in force then.
  final SubscriptionStatus status;

  /// How the subscription is paid for, which is what says whether adding a card
  /// changes anything about it.
  final SubscriptionCollectionMethod collection_method;

  /// The lowercase ISO 4217 code the subscription bills in, for example `eur`.
  final core.String currency;

  /// What the subscription bills, one entry per line.
  final core.List<OrganizationSubscriptionItem> items;

  /// When the current billing period closes. The Data API subscription bills by
  /// the month, so this is the end of the current month of usage, which is when
  /// the requests made in it are invoiced. While `cancel_at_period_end` is
  /// true, it is also when the subscription ends.
  final core.DateTime current_period_end_at;

  /// Whether the subscription ends at `current_period_end_at`: its end was
  /// scheduled by `deleteOrganizationBillingSubscription`, or by the
  /// organization's agreement with Mountaya taking over its billing. It is
  /// still in force until then, so the capabilities it grants are unaffected
  /// while this is true, and the period is invoiced as usual when it closes.
  /// `postOrganizationBillingSubscription` takes the end back before then.
  final core.bool cancel_at_period_end;

  /// Whether billing is suspended. A paused subscription invoices nothing and
  /// suspends the capabilities it grants exactly as a canceled one does; the
  /// flag is here so a client can say that it was paused rather than canceled,
  /// which is a different thing to ask the payer to fix.
  final core.bool paused;

  /// When the subscription ended, null while it has not. One that ran to the
  /// end of its period ended at `current_period_end_at`; one ended inside it,
  /// as at the end of dunning, ended earlier, while `current_period_end_at`
  /// keeps the end of the month its period would have run to. The last day it
  /// bills is the UTC day of the instant before it.
  final core.DateTime? ended_at;

  /// Why the subscription ended, null while it has not, or when the payment
  /// provider recorded no reason. An organization whose subscription ended
  /// `payment-failed` still owes its unpaid invoices, the final one included,
  /// and its first card or a reopen pays them before the Data API opens again:
  /// `getOrganizationBillingInvoices` lists them.
  final SubscriptionEndReason? end_reason;

  /// The discount on this subscription: on the Data API subscription, the one
  /// the promotion code given to `postOrganizationBillingProvision` put on it
  /// when the organization's first card opened it. Absent when it carries none.
  final SubscriptionDiscount? discount;

  /// Reads an `OrganizationSubscription` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationSubscription fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSubscription(
      status: wire.field(map, 'status', SubscriptionStatus.fromJson),
      collection_method: wire.field(
        map,
        'collection_method',
        SubscriptionCollectionMethod.fromJson,
      ),
      currency: wire.field(map, 'currency', wire.string),
      items: wire.field(
        map,
        'items',
        wire.listOf(OrganizationSubscriptionItem.fromJson),
      ),
      current_period_end_at: wire.field(
        map,
        'current_period_end_at',
        wire.dateTime,
      ),
      cancel_at_period_end: wire.field(
        map,
        'cancel_at_period_end',
        wire.boolean,
      ),
      paused: wire.field(map, 'paused', wire.boolean),
      ended_at: wire.fieldOrNull(map, 'ended_at', wire.dateTime),
      end_reason: wire.fieldOrNull(
        map,
        'end_reason',
        SubscriptionEndReason.fromJson,
      ),
      discount: wire.fieldOrNull(
        map,
        'discount',
        SubscriptionDiscount.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'status': status,
    'collection_method': collection_method,
    'currency': currency,
    'items': [for (final e0 in items) e0.toJson()],
    'current_period_end_at': wire.writeDateTime(current_period_end_at),
    'cancel_at_period_end': cancel_at_period_end,
    'paused': paused,
    'ended_at': wire.orNull(ended_at, wire.writeDateTime),
    'end_reason': end_reason,
    'discount': ?discount?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSubscription &&
          other.status == status &&
          other.collection_method == collection_method &&
          other.currency == currency &&
          wire.same(other.items, items) &&
          other.current_period_end_at == current_period_end_at &&
          other.cancel_at_period_end == cancel_at_period_end &&
          other.paused == paused &&
          other.ended_at == ended_at &&
          other.end_reason == end_reason &&
          other.discount == discount);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    status,
    collection_method,
    currency,
    wire.hashOf(items),
    current_period_end_at,
    cancel_at_period_end,
    paused,
    ended_at,
    end_reason,
    discount,
  ]);
}
