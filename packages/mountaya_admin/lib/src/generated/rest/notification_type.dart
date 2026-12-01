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

/// A notification email Mountaya sends a person about an organization.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const NotificationType(core.String value)
    implements core.String {
  /// Somebody invited the address to the organization. Sent to the address
  /// invited, always.
  static const NotificationType invitation = NotificationType('invitation');

  /// Somebody else changed the member's role. A security notification: always
  /// sent, and never turned off.
  static const NotificationType memberRoleChanged = NotificationType(
    'member-role-changed',
  );

  /// Somebody else removed the member from the organization. A security
  /// notification: always sent, and never turned off.
  static const NotificationType memberRemoved = NotificationType(
    'member-removed',
  );

  /// Somebody else deleted one of the organization's collections. Sent to every
  /// member, unless they turned it off.
  static const NotificationType collectionDeleted = NotificationType(
    'collection-deleted',
  );

  /// Every delivery to one of the organization's webhook endpoints has failed
  /// for 24 hours. Sent to owners and admins, unless they turned it off.
  static const NotificationType webhookEndpointFailing = NotificationType(
    'webhook-endpoint-failing',
  );

  /// One of the organization's webhook endpoints was disabled. Sent to owners
  /// and admins, unless they turned it off.
  static const NotificationType webhookEndpointDisabled = NotificationType(
    'webhook-endpoint-disabled',
  );

  /// Reads a `NotificationType` from its wire value, which may be one this
  /// build has never seen.
  static NotificationType fromJson(core.Object? json) =>
      NotificationType(wire.string(json));
}
