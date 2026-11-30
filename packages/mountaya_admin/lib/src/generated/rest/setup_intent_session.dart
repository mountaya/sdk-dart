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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// A single-use secret for collecting a card in the caller's own page rather
/// than sending the payer elsewhere. Hand `client_secret` to Stripe Elements,
/// which confirms the card in the browser, then name the confirmed setup intent
/// on `postOrganizationBillingPaymentMethod` to save the card against the
/// organization.
final class SetupIntentSession {
  /// Creates a `SetupIntentSession` from the properties it is given.
  const SetupIntentSession({required this.client_secret});

  /// The secret Stripe Elements confirms the card with. It is single-use and
  /// belongs to this organization alone.
  final core.String client_secret;

  /// Reads a `SetupIntentSession` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SetupIntentSession fromJson(core.Object? json) {
    final map = wire.object(json);
    return SetupIntentSession(
      client_secret: wire.field(map, 'client_secret', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'client_secret': client_secret,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SetupIntentSession && other.client_secret == client_secret);

  @core.override
  core.int get hashCode => core.Object.hashAll([client_secret]);
}
