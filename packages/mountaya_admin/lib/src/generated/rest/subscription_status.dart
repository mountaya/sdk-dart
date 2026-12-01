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

/// Lifecycle state of a subscription. It is the value the organization's `data`
/// capability follows, where the organization holds the Data API by its
/// subscription. `canceled`, `unpaid`, `incomplete-expired` and `paused`
/// suspend what the subscription grants, as does a subscription that reads
/// `active` with its `paused` flag set, and a request that needed one of those
/// capabilities answers `402` rather than failing silently. `active`,
/// `trialing` and `incomplete` keep what it grants in force, and so does
/// `past-due` once the subscription has paid an invoice. `past-due` is the
/// window, at most 7 days, in which a failed renewal is retried. Once every
/// retry has failed the subscription reads `unpaid`, and Mountaya ends it,
/// `canceled` with `end_reason` `payment-failed`, raising a final invoice for
/// the requests made since the last one. A subscription that has never paid an
/// invoice keeps nothing from its first failed payment. No operation in this
/// contract opens a subscription that reads `trialing`, `incomplete` or
/// `incomplete-expired`: the Data API subscription is opened by the
/// organization's first card and reads `active` from that moment, or is not
/// opened at all when that card is refused, or when the customer, or that card,
/// still owes an invoice, which is the `402` and opens nothing, so those three
/// are read only on a subscription Mountaya arranged separately. A status
/// outside these eight, which the payment provider may add, is published in the
/// same kebab-case and suspends what the subscription grants; treat it as
/// unrecognized rather than as an error.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SubscriptionStatus(core.String value)
    implements core.String {
  /// In force. The Data API subscription opens in this status. Its usage is
  /// billed from the moment it opens, the requests of the day it opens
  /// included. Each billing period is the calendar month in UTC, the first one
  /// ending with the month it opens in, and is invoiced at the start of the
  /// next.
  static const SubscriptionStatus active = SubscriptionStatus('active');

  /// On a trial, and in force for as long as it runs. No operation in this
  /// contract opens one, so it is read only on a subscription agreed
  /// separately.
  static const SubscriptionStatus trialing = SubscriptionStatus('trialing');

  /// A payment failed and the retry window, at most 7 days, is still open.
  static const SubscriptionStatus pastDue = SubscriptionStatus('past-due');

  /// Ended. `end_reason` says why.
  static const SubscriptionStatus canceled = SubscriptionStatus('canceled');

  /// An invoice is still unpaid after every retry. Mountaya then ends the
  /// subscription with a final invoice, so a client reads this status only
  /// briefly.
  static const SubscriptionStatus unpaid = SubscriptionStatus('unpaid');

  /// The first payment has not succeeded.
  static const SubscriptionStatus incomplete = SubscriptionStatus('incomplete');

  /// The first payment was not completed in time and the subscription expired.
  static const SubscriptionStatus incompleteExpired = SubscriptionStatus(
    'incomplete-expired',
  );

  /// Paused, and billing nothing for as long as it stays so.
  static const SubscriptionStatus paused = SubscriptionStatus('paused');

  /// Reads a `SubscriptionStatus` from its wire value, which may be one this
  /// build has never seen.
  static SubscriptionStatus fromJson(core.Object? json) =>
      SubscriptionStatus(wire.string(json));
}
