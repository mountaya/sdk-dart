// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'package:mountaya_client/src/transport/contracts/operation_caller.dart';

import 'admin_billing.dart';
import 'admin_invitations.dart';
import 'admin_keys.dart';
import 'admin_members.dart';
import 'admin_organizations.dart';
import 'admin_sessions.dart';
import 'admin_users.dart';
import 'admin_webhooks.dart';

/// The `admin` operations of the Map Studio API, one getter to a resource.
final class Admin {
  /// The `admin` operations, each called through the transport handed in.
  const Admin._(this._caller);

  final OperationCaller _caller;

  /// The `admin.billing` operations.
  AdminBilling get billing => adminBillingOf(_caller);

  /// The `admin.invitations` operations.
  AdminInvitations get invitations => adminInvitationsOf(_caller);

  /// The `admin.keys` operations.
  AdminKeys get keys => adminKeysOf(_caller);

  /// The `admin.members` operations.
  AdminMembers get members => adminMembersOf(_caller);

  /// The `admin.organizations` operations.
  AdminOrganizations get organizations => adminOrganizationsOf(_caller);

  /// The `admin.sessions` operations.
  AdminSessions get sessions => adminSessionsOf(_caller);

  /// The `admin.users` operations.
  AdminUsers get users => adminUsersOf(_caller);

  /// The `admin.webhooks` operations.
  AdminWebhooks get webhooks => adminWebhooksOf(_caller);
}

/// Returns the accessor `Admin` over [caller], the transport every one of its
/// operations is called through.
Admin adminOf(OperationCaller caller) => Admin._(caller);
