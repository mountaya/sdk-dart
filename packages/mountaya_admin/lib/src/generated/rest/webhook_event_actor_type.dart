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

/// Who made the change a webhook event records.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookEventActorType(core.String value)
    implements core.String {
  /// A person, named by `actor.user_id`: the user a session token names, or a
  /// person signed in to Mountaya's web application, Mountaya's support
  /// included when it acts as that person, at their request. The person
  /// declining an invitation is named by no `actor.user_id`.
  static const WebhookEventActorType user = WebhookEventActorType('user');

  /// A request made under a publishable key with no user behind it, named by
  /// `actor.key_id`.
  static const WebhookEventActorType key = WebhookEventActorType('key');

  /// Mountaya itself: a schedule, what the payment provider reports, or
  /// Mountaya's staff acting on the organization's agreement.
  static const WebhookEventActorType mountaya = WebhookEventActorType(
    'mountaya',
  );

  /// Reads a `WebhookEventActorType` from its wire value, which may be one this
  /// build has never seen.
  static WebhookEventActorType fromJson(core.Object? json) =>
      WebhookEventActorType(wire.string(json));
}
