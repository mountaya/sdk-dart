// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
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

/// The facts of `postOrganizationLookup` the transport reads at request time,
/// as `sdk/model.json` states them.
const OperationDeclaration postOrganizationLookupDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'postOrganizationLookup',
      method: 'POST',
      path: '/v1/organizations/lookup',
      idempotent: true,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.none,
        acceptsShareToken: false,
        requiresSession: false,
        requiresSecretKey: false,
        takesNoCredential: true,
        pendingInvitee: false,
      ),
      declaresIdempotencyKey: false,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 404, 413, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['ETag', 'X-Request-Id'],
      },
    );

/// The `studio.organizations` operations of the Map Studio API, one method to
/// an operation.
final class StudioOrganizations {
  /// The operations, each called through the transport handed in.
  const StudioOrganizations._(this._caller);

  final OperationCaller _caller;

  /// Resolve the organization a publishable key belongs to.
  ///
  /// Takes a publishable key and returns the organization it was minted for. It
  /// is the bootstrap read an embed host makes before it knows anything: given
  /// only the key it was configured with, it needs the branding, the theme and
  /// the `safety_rules` its host page will be checked against, and it has no
  /// organization id to ask `getOrganization` with.
  ///
  /// It is the one operation here that takes NO credential. The key travels in
  /// the body as the subject of the question rather than in `X-API-Key` as the
  /// answer to one, which is why sending it as a header does nothing. The
  /// answer is the organization exactly as `getOrganization` serves it: its
  /// identity, its settings and `white_label`, which is everything an embed
  /// paints by and nothing about the account behind it. Neither blanket refusal
  /// in this document's introduction applies here.
  ///
  /// UNKNOWN, REVOKED and UNDER-SCOPED keys, and every key of a canceled
  /// organization, all answer `404` with the same body. What an embed needs is
  /// the `publishing` scope, or the `studio-embedded` scope that includes it,
  /// and no other scope is asked for. A key that exists but carries neither is
  /// refused exactly as one that never existed, so this cannot be used to sort
  /// real keys from invented ones, and there is deliberately no `403` for the
  /// same reason: a refusal that said "this key is real but not for you" would
  /// be the oracle the single answer exists to close.
  ///
  /// Whether the organization holds Map Publishing is not asked here: an
  /// organization whose agreement does not include it is answered `200` all the
  /// same, and the reads its embed then makes, `getOrganization` among them,
  /// answer the plain `402` `PAYMENT_REQUIRED` while it does not. So a `200`
  /// says the key can open an embed, not that the embed will draw.
  ///
  /// It is limited to 60 requests a minute per client IP address rather than
  /// per organization, since there is no organization until it answers, an IPv6
  /// address counted by its `/64` prefix. Every request counts, a `404`
  /// included, and one past the limit is a `429` carrying `Retry-After`, the
  /// seconds left in the minute. The limit is best effort.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<rest_schema.Organization, core.Map<core.String, core.Object?>?>
  >
  postOrganizationLookup({
    required rest_schema.OrganizationLookupParams body,
    RequestOptions? options,
  }) async => _caller.call(
    postOrganizationLookupDeclaration,
    decodeData: rest_schema.Organization.fromJson,
    decodeMetadata: wire.openMapOrNull,
    body: JsonBody(body.toJson()),
    options: options,
  );
}

/// Returns the accessor `StudioOrganizations` over [caller], the transport
/// every one of its operations is called through.
StudioOrganizations studioOrganizationsOf(OperationCaller caller) =>
    StudioOrganizations._(caller);
