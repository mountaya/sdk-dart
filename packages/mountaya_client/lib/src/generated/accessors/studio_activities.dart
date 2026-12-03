// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../rest_schema.dart' as rest_schema;
import '../../transport/contracts/operation_caller.dart';
import '../../transport/contracts/operation_declaration.dart';
import '../../transport/contracts/request_options.dart';
import '../../transport/contracts/response.dart';
import '../wire.dart' as wire;

/// The facts of `getActivities` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getActivitiesDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getActivities',
  method: 'GET',
  path: '/v1/activities',
  idempotent: true,
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: true,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  declaresIdempotencyKey: false,
  isConditional: false,
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 402, 403, 429, 500, 504],
  tasks: [],
  successHeaders: {
    200: ['X-Request-Id'],
  },
);

/// The `studio.activities` operations of the Map Studio API, one method to an
/// operation.
final class StudioActivities {
  /// The operations, each called through the transport handed in.
  const StudioActivities._(this._caller);

  final OperationCaller _caller;

  /// List all activity categories and their activities.
  ///
  /// Returns all available activities grouped by category. Each activity
  /// includes its capabilities (e.g., routing support, elevation profiles). It
  /// is a catalog, the same for every caller, so it is not paged: every
  /// category comes back at once.
  ///
  /// Reads are limited per minute. A publishable key sent without a session
  /// token, or with one minted without `user_id`, is held to 600 per client IP
  /// address and then 6000 per organization; a key with a session token naming
  /// a user to 1200 per user the token names and then 6000 per organization,
  /// counted apart from the reads made under the key alone; and a share token
  /// to 600 per client IP address and then 6000 per organization that owns the
  /// link. Past any of them the read is a `429` carrying `Retry-After`. A share
  /// token not resolved moments earlier is refused the same way when its client
  /// IP address has had 60 unknown share tokens refused within the minute.
  ///
  /// Requires a publishable key with the `publishing` scope, or the
  /// `studio-embedded` scope that includes it, or a share token: a share view
  /// names each segment's activity from the same catalog an embed does.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      core.List<rest_schema.CategoryActivities>,
      core.Map<core.String, core.Object?>?
    >
  >
  getActivities({RequestOptions? options}) async => _caller.call(
    getActivitiesDeclaration,
    decodeData: wire.listOf(rest_schema.CategoryActivities.fromJson),
    decodeMetadata: wire.openMapOrNull,
    options: options,
  );
}

/// Returns the accessor `StudioActivities` over [caller], the transport every
/// one of its operations is called through.
StudioActivities studioActivitiesOf(OperationCaller caller) =>
    StudioActivities._(caller);
