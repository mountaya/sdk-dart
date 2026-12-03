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

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The setup intent to save a card from, after Stripe Elements has confirmed it
/// in the browser. It is checked against the organization before anything is
/// saved: one that is unknown or belongs to another organization is a `404`,
/// the two answered alike, and one of this organization that has not been
/// confirmed, or that carries no payment method, is a `409` naming
/// `setup_intent_id`. One that is still processing, as a SEPA Direct Debit
/// mandate is for a while, is accepted.
final class OrganizationBillingPaymentMethodParams {
  /// Creates an `OrganizationBillingPaymentMethodParams` from the properties it
  /// is given.
  const OrganizationBillingPaymentMethodParams({required this.setup_intent_id});

  /// Identifier of the confirmed setup intent, as returned by
  /// `postOrganizationBillingPaymentMethodSetup` and confirmed by Stripe
  /// Elements: `seti_` and at most 250 more letters, digits and underscores.
  final core.String setup_intent_id;

  /// Reads an `OrganizationBillingPaymentMethodParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationBillingPaymentMethodParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationBillingPaymentMethodParams(
      setup_intent_id: wire.field(map, 'setup_intent_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'setup_intent_id': setup_intent_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationBillingPaymentMethodParams &&
          other.setup_intent_id == setup_intent_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([setup_intent_id]);
}
