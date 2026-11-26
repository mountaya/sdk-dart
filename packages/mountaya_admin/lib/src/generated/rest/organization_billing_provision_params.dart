// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.9.0, model digest
// f9ded6dd4ca71cb8f89c6974c42adec77509ee9a19e5afd01c31b6ea9dcc33ea.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// How to open an organization's billing. Provisioning opens the billing
/// account and no subscription, and charges nothing. The metered Data API
/// subscription is opened by the first card the organization saves, unless the
/// customer, or that card, still owes an invoice, which is the `402` and opens
/// nothing, and is invoiced at the end of each billing period, a month counted
/// from the day it opened, for the requests made in it, so there is no interval
/// to choose and the one thing a caller decides here is the promotion code.
final class OrganizationBillingProvisionParams {
  /// Creates an `OrganizationBillingProvisionParams` from the properties it is
  /// given.
  const OrganizationBillingProvisionParams({this.promotion_code});

  /// A promotion code for the organization's first Data API subscription, as it
  /// was handed to the customer. It is checked against this organization, so a
  /// code restricted to another customer is refused with a `400`, and so is any
  /// code given to an organization that has already held a Data API
  /// subscription, which no code applies to. An accepted one is recorded, and
  /// applied when the first card opens the subscription. Omitted, none is
  /// recorded, and one recorded by an earlier call is cleared. Letters, digits,
  /// hyphens and underscores, at most 64, the form a code takes wherever it is
  /// read.
  final core.String? promotion_code;

  /// Reads an `OrganizationBillingProvisionParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationBillingProvisionParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationBillingProvisionParams(
      promotion_code: wire.fieldOrNull(map, 'promotion_code', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'promotion_code': ?promotion_code,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationBillingProvisionParams &&
          other.promotion_code == promotion_code);

  @core.override
  core.int get hashCode => core.Object.hashAll([promotion_code]);
}
