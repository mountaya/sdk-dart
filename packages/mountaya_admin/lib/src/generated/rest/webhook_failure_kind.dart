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

/// How an attempt failed. `internal` is Mountaya's; every other kind is the
/// receiver's.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookFailureKind(core.String value)
    implements core.String {
  /// The endpoint did not answer within 10 seconds.
  static const WebhookFailureKind timeout = WebhookFailureKind('timeout');

  /// No connection could be made to the endpoint's host, or it closed before
  /// answering.
  static const WebhookFailureKind connection = WebhookFailureKind('connection');

  /// The endpoint's TLS was refused: a certificate that does not verify, or a
  /// version older than 1.2.
  static const WebhookFailureKind tls = WebhookFailureKind('tls');

  /// The endpoint answered a `3xx`, which is never followed.
  static const WebhookFailureKind redirect = WebhookFailureKind('redirect');

  /// The endpoint answered a status other than `2xx` or `3xx`;
  /// `response_status` names it.
  static const WebhookFailureKind httpStatus = WebhookFailureKind(
    'http-status',
  );

  /// The endpoint's host resolved to an address Mountaya never delivers to,
  /// such as a private or loopback one.
  static const WebhookFailureKind refusedAddress = WebhookFailureKind(
    'refused-address',
  );

  /// The email bounced.
  static const WebhookFailureKind bounced = WebhookFailureKind('bounced');

  /// The recipient's mail server does not know the address.
  static const WebhookFailureKind unknownMailbox = WebhookFailureKind(
    'unknown-mailbox',
  );

  /// The address is on a blocklist, so the email was not sent.
  static const WebhookFailureKind blocklisted = WebhookFailureKind(
    'blocklisted',
  );

  /// The recipient's mail server took the email for spam.
  static const WebhookFailureKind spam = WebhookFailureKind('spam');

  /// Mountaya could not make the attempt, through no fault of the receiver.
  static const WebhookFailureKind internal = WebhookFailureKind('internal');

  /// Reads a `WebhookFailureKind` from its wire value, which may be one this
  /// build has never seen.
  static WebhookFailureKind fromJson(core.Object? json) =>
      WebhookFailureKind(wire.string(json));
}
