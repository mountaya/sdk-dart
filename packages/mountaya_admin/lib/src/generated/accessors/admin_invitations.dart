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

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/pagination/pagination.dart';
import 'package:mountaya_client/src/transport/contracts/operation_caller.dart';
import 'package:mountaya_client/src/transport/contracts/operation_declaration.dart';
import 'package:mountaya_client/src/transport/contracts/request_options.dart';
import 'package:mountaya_client/src/transport/contracts/response.dart';

import '../../../admin_schema.dart' as admin_schema;

/// The facts of `deleteOrganizationInvitation` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration deleteOrganizationInvitationDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'deleteOrganizationInvitation',
      method: 'DELETE',
      path: '/v1/organizations/{organization_id}/invitations/{invitation_id}',
      idempotent: true,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.required,
        acceptsShareToken: false,
        requiresSession: true,
        requiresSecretKey: false,
        takesNoCredential: false,
        pendingInvitee: false,
      ),
      declaresIdempotencyKey: true,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 409, 429, 500, 504],
      tasks: ['organization.invitation.revoke'],
      successHeaders: {
        200: ['Idempotent-Replayed', 'X-Request-Id'],
      },
    );

/// The facts of `getOrganizationInvitation` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationInvitationDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationInvitation',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/invitations/{invitation_id}',
      idempotent: true,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.optional,
        acceptsShareToken: false,
        requiresSession: true,
        requiresSecretKey: false,
        takesNoCredential: false,
        pendingInvitee: false,
      ),
      declaresIdempotencyKey: false,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `getOrganizationInvitations` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationInvitationsDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationInvitations',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/invitations',
      idempotent: true,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.optional,
        acceptsShareToken: false,
        requiresSession: true,
        requiresSecretKey: false,
        takesNoCredential: false,
        pendingInvitee: false,
      ),
      declaresIdempotencyKey: false,
      isConditional: false,
      pagination: PaginationDeclaration(
        sort: ['-created_at', 'created_at'],
        defaultSort: '-created_at',
      ),
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `postOrganizationInvitation` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration postOrganizationInvitationDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'postOrganizationInvitation',
      method: 'POST',
      path: '/v1/organizations/{organization_id}/invitations',
      idempotent: false,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.required,
        acceptsShareToken: false,
        requiresSession: true,
        requiresSecretKey: false,
        takesNoCredential: false,
        pendingInvitee: false,
      ),
      declaresIdempotencyKey: true,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [201],
      errorStatuses: [400, 401, 403, 404, 409, 413, 429, 500, 504],
      tasks: ['organization.invitation.create'],
      successHeaders: {
        201: ['Idempotent-Replayed', 'Location', 'X-Request-Id'],
      },
    );

/// The `admin.invitations` operations of the Map Studio API, one method to an
/// operation.
final class AdminInvitations {
  /// The operations, each called through the transport handed in.
  const AdminInvitations._(this._caller);

  final OperationCaller _caller;

  /// Withdraw a pending invitation.
  ///
  /// Withdraws an invitation still waiting for an answer, which frees its seat.
  /// The person it names cannot accept it afterwards, and the address may be
  /// invited again.
  /// - Owner or admin only (403 otherwise), whatever role the invitation
  ///   grants: withdrawing grants nothing.
  /// - Withdrawing is an act on the invitation's state rather than on a
  ///   resource, so an invitation already gone answers 200 and changes nothing:
  ///   one already declined, withdrawn or lapsed, and an identifier naming no
  ///   invitation of this organization at all. A withdrawal sent again, or
  ///   racing the person's own answer, is therefore not an error.
  /// - An invitation already accepted is gone as well: the person is a member,
  ///   and `deleteOrganizationMember` removes them.
  ///
  /// Requires a publishable key with the `management` scope AND a session token
  /// naming a user, a member with the owner or admin role, whom the request
  /// acts as. A session token minted without `user_id` is refused with **401**,
  /// and a publishable key without a session token is not accepted here: a key
  /// written to be shipped in a browser cannot be sufficient on its own to read
  /// or change an organization's account.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<Response<core.Object?, core.Map<core.String, core.Object?>?>>
  deleteOrganizationInvitation({
    required core.String organization_id,
    required core.String invitation_id,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    deleteOrganizationInvitationDeclaration,
    decodeData: wire.any,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'invitation_id': invitation_id,
    },
    idempotencyKey: idempotencyKey,
    options: options,
  );

  /// Retrieve a pending invitation.
  ///
  /// Returns one invitation to the organization that is still waiting for an
  /// answer: the address it names, the role accepting grants, who made it, and
  /// when it lapses. Once the person accepts or declines it, or it is withdrawn
  /// or lapses, it is gone and its identifier is a 404; a person who accepted
  /// is a member `getOrganizationMembers` lists.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user is a member of the organization, in any
  ///   role, and is a 403 otherwise.
  ///
  /// Like every read made with a session token naming a user, it is limited to
  /// 1200 a minute per user the token names and then to 6000 a minute per
  /// organization, and one made with a session token minted without `user_id`
  /// is held as the key alone is, to 600 a minute per client IP address and
  /// then 6000 per organization; past either, the answer is a `429` carrying
  /// `Retry-After`.
  ///
  /// Requires a publishable key with the `management` scope AND a session
  /// token. A publishable key without a session token is not accepted here: a
  /// key written to be shipped in a browser cannot be sufficient on its own to
  /// read or change an organization's account.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      admin_schema.OrganizationInvitation,
      core.Map<core.String, core.Object?>?
    >
  >
  getOrganizationInvitation({
    required core.String organization_id,
    required core.String invitation_id,
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationInvitationDeclaration,
    decodeData: admin_schema.OrganizationInvitation.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'invitation_id': invitation_id,
    },
    options: options,
  );

  /// List an organization's pending invitations.
  ///
  /// Returns the invitations to the organization still waiting for an answer:
  /// the address each names, the role accepting grants, who made it, and when
  /// it lapses. An invitation leaves this listing when the person accepts it,
  /// and is then a member `getOrganizationMembers` lists, when they decline it,
  /// when it is withdrawn, or when it expires thirty days after it was made.
  /// Every invitation listed holds a seat.
  /// - It names addresses and never accounts: whether an account carries an
  ///   address is not part of the answer.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user is a member of the organization, in any
  ///   role, and is a 403 otherwise. Inviting and withdrawing take the owner or
  ///   admin role.
  /// - The listing pages by cursor. `role` narrows it to the invitations
  ///   granting one role, and `sort` orders it by `created_at`, newest first
  ///   unless asked otherwise. Follow
  ///   `extensions.metadata.pagination.next_cursor` until it reads `null`,
  ///   which is the end of the listing.
  ///
  /// Like every read made with a session token naming a user, it is limited to
  /// 1200 a minute per user the token names and then to 6000 a minute per
  /// organization, and one made with a session token minted without `user_id`
  /// is held as the key alone is, to 600 a minute per client IP address and
  /// then 6000 per organization; past either, the answer is a `429` carrying
  /// `Retry-After`.
  ///
  /// Requires a publishable key with the `management` scope AND a session
  /// token. A publishable key without a session token is not accepted here: a
  /// key written to be shipped in a browser cannot be sufficient on its own to
  /// read or change an organization's account.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      core.List<admin_schema.OrganizationInvitation>,
      rest_schema.ListMetadata
    >
  >
  getOrganizationInvitations({
    required core.String organization_id,
    admin_schema.GetOrganizationInvitationsQuery query =
        const admin_schema.GetOrganizationInvitationsQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationInvitationsDeclaration,
    decodeData: wire.listOf(admin_schema.OrganizationInvitation.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getOrganizationInvitations` answers, one row at a time,
  /// requesting a page only once the rows before it were handed on
  /// (`transport.pagination.walk`).
  ///
  /// Every request sends `query`, its filters and `sort` included, with its
  /// `limit` replaced by `pageSize`, from 1 to 100, and its `cursor` by the one
  /// the walk has reached, starting from `query`'s own, so a walk resumes where
  /// an earlier one stopped. It follows every page for as long as a
  /// `next_cursor` names one, an empty page included, and stops at a null
  /// `next_cursor`, at `maxPages` requests, which raises nothing, or at a
  /// cursor it has already sent, which raises the base `ApiException`. A
  /// `pageSize` or a `maxPages` out of its range is a `ConfigurationException`
  /// before any request, and a cancelled subscription requests no further page.
  ///
  /// `options` overrides what every request of the walk may of the client's
  /// configuration, and its signal, once aborted, ends the walk with its
  /// reason.
  core.Stream<admin_schema.OrganizationInvitation>
  walkGetOrganizationInvitations({
    required core.String organization_id,
    admin_schema.GetOrganizationInvitationsQuery query =
        const admin_schema.GetOrganizationInvitationsQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getOrganizationInvitationsDeclaration,
    decodeRow: admin_schema.OrganizationInvitation.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Invite somebody to an organization by email.
  ///
  /// Invites one address, with the role the person holds once they accept. A
  /// client inviting several people sends one request for each. Nothing is sent
  /// to the address: telling the person is the caller's to do. The person finds
  /// the invitation through `getMyInvitations` once their account has verified
  /// the address, under a session token `postSession` mints for them before
  /// they have joined, and answers it with `postMyInvitationAccept` or
  /// `deleteMyInvitation`.
  /// - Owner or admin only (403 otherwise). Under a key, inviting as `admin` is
  ///   a 403 whoever asks, the owner included, whose session under a key is
  ///   answered as an admin's: only the owner invites an admin, signed in to
  ///   Mountaya's web application.
  /// - Any well-formed address is accepted, stored trimmed and lowercased, and
  ///   answered alike whether or not an account carries it, so this cannot be
  ///   used to learn which addresses have accounts. An address no account
  ///   carries waits for the person to sign up and verify it.
  /// - An address that already belongs to a member, or that already has an
  ///   invitation waiting for an answer, is a 409 naming which, so a second
  ///   request for one address never makes a second invitation. To change the
  ///   role of a waiting invitation, withdraw it with
  ///   `deleteOrganizationInvitation` and invite again.
  /// - `owner` is never granted by invitation, so asking for it is a 400.
  /// - Every invitation holds a seat from the moment it is made, and seats
  ///   count the organization's members and its unexpired invitations together.
  ///   One that would take that count past the seats the organization's
  ///   agreement allows is a 429 coded `LIMIT_REACHED`, whose
  ///   `extensions.metadata.limit` reads `seats`; an agreement that names no
  ///   seat limit allows any number. Invitations sent at the same moment cannot
  ///   both take the last seat. It clears when a member is removed or leaves,
  ///   an invitation is declined, withdrawn or lapses, or the organization's
  ///   agreement allows more seats.
  /// - At most 500 invitations wait at once in an organization: one more is a
  ///   429 coded `LIMIT_REACHED`, whose `extensions.metadata.limit` reads
  ///   `pending-invitations`, and which no agreement raises, so it clears only
  ///   as invitations are answered, withdrawn or lapse.
  /// - Neither ceiling carries `Retry-After`, since no wait lifts it, and
  ///   `extensions.metadata` carries how many it allows, `allowed`, and how
  ///   many are held, `used`. Nothing is invited. The seats are asked before
  ///   the invitations waiting, and both after every other refusal, so a
  ///   request refused with a `400`, a `409`, or a `403` for the caller's role
  ///   is answered that way whatever is left of either.
  /// - An invitation lapses thirty days after it is made if nobody answers it,
  ///   which frees its seat and lets the address be invited again.
  /// - Invitations are limited to 30 per minute for the user the session token
  ///   names, and to 200 per day for the organization; past either limit the
  ///   answer is a `429` carrying `Retry-After`. An invitation counts toward
  ///   the organization's day only once the user is known to be one of its
  ///   owners or admins and the request is well formed: one refused with a
  ///   `400`, or with the `403` of a role that may not send it, never spends
  ///   it, so nobody outside the organization can use up its day.
  ///
  /// Requires a publishable key with the `management` scope AND a session token
  /// naming a user, a member with the owner or admin role, whom the request
  /// acts as. A session token minted without `user_id` is refused with **401**,
  /// and a publishable key without a session token is not accepted here: a key
  /// written to be shipped in a browser cannot be sufficient on its own to read
  /// or change an organization's account.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      admin_schema.OrganizationInvitation,
      core.Map<core.String, core.Object?>?
    >
  >
  postOrganizationInvitation({
    required core.String organization_id,
    required admin_schema.OrganizationInvitationCreateParams body,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    postOrganizationInvitationDeclaration,
    decodeData: admin_schema.OrganizationInvitation.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    options: options,
  );
}

/// Returns the accessor `AdminInvitations` over [caller], the transport every
/// one of its operations is called through.
AdminInvitations adminInvitationsOf(OperationCaller caller) =>
    AdminInvitations._(caller);
