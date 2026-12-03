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

/// Whose a failed attempt is. A receiver's failure counts against the
/// endpoint's success rate; Mountaya's counts against Mountaya's service
/// availability, never against the endpoint.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookFailureClass(core.String value)
    implements core.String {
  /// The receiver's: the endpoint, its network or its certificate, or the
  /// recipient's mailbox.
  static const WebhookFailureClass receiver = WebhookFailureClass('receiver');

  /// Mountaya's: the attempt could not be made through no fault of the
  /// receiver. It is retried like any other.
  static const WebhookFailureClass mountaya = WebhookFailureClass('mountaya');

  /// Reads a `WebhookFailureClass` from its wire value, which may be one this
  /// build has never seen.
  static WebhookFailureClass fromJson(core.Object? json) =>
      WebhookFailureClass(wire.string(json));
}
