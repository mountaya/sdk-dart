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

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/pagination/pagination.dart';
import 'package:mountaya_client/src/transport/contracts/operation_caller.dart';
import 'package:mountaya_client/src/transport/contracts/operation_declaration.dart';
import 'package:mountaya_client/src/transport/contracts/request_options.dart';
import 'package:mountaya_client/src/transport/contracts/response.dart';

import '../../../admin_schema.dart' as admin_schema;

/// The facts of `deleteMyInvitation` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration deleteMyInvitationDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'deleteMyInvitation',
  method: 'DELETE',
  path: '/v1/me/invitations/{invitation_id}',
  idempotent: true,
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.required,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: true,
  ),
  declaresIdempotencyKey: true,
  isConditional: false,
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 402, 403, 404, 409, 429, 500, 504],
  tasks: ['organization.invitation.decline'],
  successHeaders: {
    200: ['Idempotent-Replayed', 'X-Request-Id'],
  },
);

/// The facts of `getMyInvitations` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getMyInvitationsDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getMyInvitations',
  method: 'GET',
  path: '/v1/me/invitations',
  idempotent: true,
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.required,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: true,
  ),
  declaresIdempotencyKey: false,
  isConditional: false,
  pagination: PaginationDeclaration(sort: []),
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 402, 403, 429, 500, 504],
  tasks: [],
  successHeaders: {
    200: ['X-Request-Id'],
  },
);

/// The facts of `getMyOrganizationNotificationPreferences` the transport reads
/// at request time, as `sdk/model.json` states them.
const OperationDeclaration getMyOrganizationNotificationPreferencesDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getMyOrganizationNotificationPreferences',
      method: 'GET',
      path: '/v1/me/organizations/{organization_id}/notification-preferences',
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
      declaresIdempotencyKey: false,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 402, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `getMyOrganizations` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getMyOrganizationsDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getMyOrganizations',
  method: 'GET',
  path: '/v1/me/organizations',
  idempotent: true,
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.required,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: true,
  ),
  declaresIdempotencyKey: false,
  isConditional: false,
  pagination: PaginationDeclaration(sort: []),
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 402, 403, 429, 500, 504],
  tasks: [],
  successHeaders: {
    200: ['X-Request-Id'],
  },
);

/// The facts of `getMyPreferences` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getMyPreferencesDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getMyPreferences',
  method: 'GET',
  path: '/v1/me/preferences',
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
  declaresIdempotencyKey: false,
  isConditional: false,
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 402, 403, 404, 429, 500, 504],
  tasks: [],
  successHeaders: {
    200: ['X-Request-Id'],
  },
);

/// The facts of `patchMyOrganizationNotificationPreferences` the transport
/// reads at request time, as `sdk/model.json` states them.
const OperationDeclaration
patchMyOrganizationNotificationPreferencesDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'patchMyOrganizationNotificationPreferences',
  method: 'PATCH',
  path: '/v1/me/organizations/{organization_id}/notification-preferences',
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
  errorStatuses: [400, 401, 402, 403, 404, 409, 413, 429, 500, 504],
  tasks: ['organization.member.notification_preferences.update'],
  successHeaders: {
    200: ['Idempotent-Replayed', 'X-Request-Id'],
  },
);

/// The facts of `patchMyPreferences` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration patchMyPreferencesDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'patchMyPreferences',
  method: 'PATCH',
  path: '/v1/me/preferences',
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
  errorStatuses: [400, 401, 402, 403, 404, 409, 413, 429, 500, 504],
  tasks: ['user.preferences.update'],
  successHeaders: {
    200: ['Idempotent-Replayed', 'X-Request-Id'],
  },
);

/// The facts of `postMyInvitationAccept` the transport reads at request time,
/// as `sdk/model.json` states them.
const OperationDeclaration postMyInvitationAcceptDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'postMyInvitationAccept',
      method: 'POST',
      path: '/v1/me/invitations/{invitation_id}/accept',
      idempotent: true,
      timeout: core.Duration(milliseconds: 30000),
      credentials: CredentialDeclaration(
        actingUser: ActingUser.required,
        acceptsShareToken: false,
        requiresSession: true,
        requiresSecretKey: false,
        takesNoCredential: false,
        pendingInvitee: true,
      ),
      declaresIdempotencyKey: true,
      isConditional: false,
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 402, 403, 404, 409, 429, 500, 504],
      tasks: ['organization.invitation.accept'],
      successHeaders: {
        200: ['Idempotent-Replayed', 'X-Request-Id'],
      },
    );

/// The `admin.users` operations of the Map Studio API, one method to an
/// operation.
final class AdminUsers {
  /// The operations, each called through the transport handed in.
  const AdminUsers._(this._caller);

  final OperationCaller _caller;

  /// Decline an invitation.
  ///
  /// Declines an invitation waiting for the user the session token names, which
  /// frees the seat it held. The organization sees it leave
  /// `getOrganizationInvitations`, and may invite the address again.
  /// - Only the invited person declines, and only an invitation that is theirs:
  ///   one made to an address their account has verified, to the key's
  ///   organization.
  /// - Declining is an act on the invitation's state rather than on a resource,
  ///   so an identifier naming nothing waiting for this user answers 200 and
  ///   changes nothing: an invitation already declined, withdrawn or lapsed,
  ///   another person's, one to an address the account has not verified, and
  ///   one that never existed. A decline racing a withdrawal is therefore not
  ///   an error, and nobody learns from it which invitation ids exist.
  /// - A user whose declined invitation was their only tie to the organization
  ///   holds nothing there afterwards, so a decline they send again is refused
  ///   with 403 unless it carries the first request's `Idempotency-Key`, which
  ///   answers it with the first one's 200.
  /// - An invitation already accepted is gone as well: the person is a member,
  ///   and leaves with `deleteOrganizationMember`.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, the invited person, whom
  /// the request acts as. A publishable key without a session token minted for
  /// `studio-embedded` naming a user, a token minted for another surface
  /// included, is refused with **401**.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<Response<core.Object?, core.Map<core.String, core.Object?>?>>
  deleteMyInvitation({
    required core.String invitation_id,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    deleteMyInvitationDeclaration,
    decodeData: wire.any,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'invitation_id': invitation_id},
    idempotencyKey: idempotencyKey,
    options: options,
  );

  /// List the invitations waiting for the acting user.
  ///
  /// Returns the invitations waiting for an answer from the user the session
  /// token names, each with the organization's name and the products it holds
  /// and the role accepting grants, so a person can decide without a second
  /// read. Under a publishable key that is the invitations to the key's
  /// organization alone.
  ///
  /// An invitation is the user's when it was made to an address their account
  /// has VERIFIED. One made to an address the account carries unverified is not
  /// listed, and is listed from the moment the account verifies it, so nobody
  /// reads an invitation by claiming an address they do not hold. A lapsed
  /// invitation is not listed.
  /// - A user who has not joined the organization reaches this with the session
  ///   token `postSession` mints for them because an invitation is waiting for
  ///   them: that is how an invited person answers before joining.
  /// - `postMyInvitationAccept` accepts an invitation and `deleteMyInvitation`
  ///   declines it.
  /// - The listing pages by cursor, newest invitation first, with invitations
  ///   made at the same instant ordered by `id`; the order is not the caller's
  ///   to choose, so the listing takes no `sort`. Follow
  ///   `extensions.metadata.pagination.next_cursor` until it reads `null`,
  ///   which is the end of the listing.
  ///
  /// Like every read made with a session token, it is limited to 1200 a minute
  /// per user the token names and then to 6000 a minute per organization; past
  /// either, the answer is a `429` carrying `Retry-After`.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of any role or
  /// a user whose invitation to the key's organization is waiting, whom the
  /// request acts as. A publishable key without a session token minted for
  /// `studio-embedded` naming a user, a token minted for another surface
  /// included, is refused with **401**.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<core.List<admin_schema.UserInvitation>, rest_schema.ListMetadata>
  >
  getMyInvitations({
    admin_schema.GetMyInvitationsQuery query =
        const admin_schema.GetMyInvitationsQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getMyInvitationsDeclaration,
    decodeData: wire.listOf(admin_schema.UserInvitation.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getMyInvitations` answers, one row at a time,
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
  core.Stream<admin_schema.UserInvitation> walkGetMyInvitations({
    admin_schema.GetMyInvitationsQuery query =
        const admin_schema.GetMyInvitationsQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getMyInvitationsDeclaration,
    decodeRow: admin_schema.UserInvitation.fromJson,
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Retrieve the acting user's notification emails for an organization.
  ///
  /// Returns which notification emails about the organization the user the
  /// session token names receives. Every one is on until the member turns it
  /// off, and the security notifications, a role changed or a removal made by
  /// somebody else, are always sent: they are listed locked, with the reason.
  /// - An owner and an admin are listed the notifications about the
  ///   organization's webhook endpoints as well; a contributor and a viewer are
  ///   not, and are sent none.
  /// - The invitation email goes to an address before it belongs to a member,
  ///   and is never listed.
  ///
  /// Like every read made with a session token, it is limited to 1200 a minute
  /// per user the token names and then to 6000 a minute per organization; past
  /// either, the answer is a `429` carrying `Retry-After`.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of the key's
  /// organization in any role, whom the request acts as. A publishable key
  /// without a session token minted for `studio-embedded` naming a user, a
  /// token minted for another surface included, is refused with **401**.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      admin_schema.NotificationPreferences,
      core.Map<core.String, core.Object?>?
    >
  >
  getMyOrganizationNotificationPreferences({
    required core.String organization_id,
    RequestOptions? options,
  }) async => _caller.call(
    getMyOrganizationNotificationPreferencesDeclaration,
    decodeData: admin_schema.NotificationPreferences.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    options: options,
  );

  /// List the acting user's memberships.
  ///
  /// Returns the memberships of the user the session token names, each carrying
  /// the organization's name and the products it holds beside the role, so a
  /// client can label the organization it acts in, and tell whether it holds
  /// Map Studio, without a second read. Under a publishable key that is the
  /// user's membership of the key's organization alone: a one-entry list, or an
  /// empty one while the user has not joined it, as a user whose invitation is
  /// still waiting has not. An invitation is not a membership:
  /// `getMyInvitations` lists those.
  ///
  /// Each entry also says what the user may use in the studio there:
  /// `studio_entitlements`, the features the organization's agreement covers
  /// for that member's role, Map Publishing's publishing, video export and
  /// embed among them. Read with a key, the features are narrowed by the
  /// organization's safety rules, as what the key is served is: the points of
  /// interest, the other overlays and the profile analysis each follow the rule
  /// that governs them. An Embedded Studio reads its viewer from them, so it
  /// shows what the agreement covers with no mapping of products to features of
  /// its own.
  ///
  /// The listing pages by cursor like every listing of what an organization or
  /// its members create, so a client written against it reads
  /// `extensions.metadata.pagination.next_cursor` and stops at `null`, which
  /// under a publishable key is always the first page. Memberships come in the
  /// order of the organizations' names; the order is not the caller's to
  /// choose, so the listing takes no `sort`.
  ///
  /// Like every read made with a session token, it is limited to 1200 a minute
  /// per user the token names and then to 6000 a minute per organization; past
  /// either, the answer is a `429` carrying `Retry-After`.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of any role or
  /// a user whose invitation to the key's organization is waiting, whom the
  /// request acts as. A publishable key without a session token minted for
  /// `studio-embedded` naming a user, a token minted for another surface
  /// included, is refused with **401**.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<core.List<admin_schema.Membership>, rest_schema.ListMetadata>
  >
  getMyOrganizations({
    admin_schema.GetMyOrganizationsQuery query =
        const admin_schema.GetMyOrganizationsQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getMyOrganizationsDeclaration,
    decodeData: wire.listOf(admin_schema.Membership.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getMyOrganizations` answers, one row at a time,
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
  core.Stream<admin_schema.Membership> walkGetMyOrganizations({
    admin_schema.GetMyOrganizationsQuery query =
        const admin_schema.GetMyOrganizationsQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getMyOrganizationsDeclaration,
    decodeRow: admin_schema.Membership.fromJson,
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Retrieve the acting user's display preferences.
  ///
  /// Returns the six preferences the user the session token names reads and
  /// renders by: the language, the theme, and the units of length, pace, slope
  /// and temperature.
  ///
  /// They belong to the PERSON, not to an organization, so the same six are
  /// read in every organization the user is a member of. They shape rendering
  /// only: no operation returns different figures because of them, and a client
  /// formats what it is given.
  ///
  /// Like every read made with a session token, it is limited to 1200 a minute
  /// per user the token names and then to 6000 a minute per organization; past
  /// either, the answer is a `429` carrying `Retry-After`.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of the key's
  /// organization in any role, whom the request acts as. A publishable key
  /// without a session token minted for `studio-embedded` naming a user, a
  /// token minted for another surface included, is refused with **401**.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<admin_schema.Preferences, core.Map<core.String, core.Object?>?>
  >
  getMyPreferences({RequestOptions? options}) async => _caller.call(
    getMyPreferencesDeclaration,
    decodeData: admin_schema.Preferences.fromJson,
    decodeMetadata: wire.openMapOrNull,
    options: options,
  );

  /// Turn the acting user's notification emails for an organization on or off.
  ///
  /// Turns notification emails about the organization on or off for the user
  /// the session token names, and answers them all afterwards. A notification
  /// left out keeps its setting. A user changes their own and nobody else's, so
  /// the operation takes no user id: it writes those of the user the session
  /// token names.
  /// - A security notification, `member-role-changed` or `member-removed`, is
  ///   always sent: naming one is a `400` naming it, and nothing is changed. So
  ///   is naming `invitation`, which no member is sent, or a webhook endpoint's
  ///   notification as a contributor or a viewer.
  /// - Any role changes them, a viewer's included, since they change nothing
  ///   the organization holds.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of the key's
  /// organization in any role, whom the request acts as. A publishable key
  /// without a session token minted for `studio-embedded` naming a user, a
  /// token minted for another surface included, is refused with **401**.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<
      admin_schema.NotificationPreferences,
      core.Map<core.String, core.Object?>?
    >
  >
  patchMyOrganizationNotificationPreferences({
    required core.String organization_id,
    required admin_schema.NotificationPreferencesUpdateParams body,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    patchMyOrganizationNotificationPreferencesDeclaration,
    decodeData: admin_schema.NotificationPreferences.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    options: options,
  );

  /// Update the acting user's display preferences.
  ///
  /// Changes any of the six preferences the user the session token names reads
  /// and renders by, and returns all six afterwards. Every field is optional
  /// and independent: what is sent is changed, what is omitted is left alone,
  /// and the reply is the whole set rather than the part that moved.
  ///
  /// They belong to the PERSON, not to an organization, so a change follows the
  /// user into every organization they are a member of. They shape rendering
  /// only: no operation returns different figures because of them, and a client
  /// formats what it is given. A user changes their own preferences and nobody
  /// else's, so the operation takes no user id: it writes those of the user the
  /// session token names.
  ///
  /// Any role changes them, a viewer's included, since they change nothing the
  /// organization holds.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, a member of the key's
  /// organization in any role, whom the request acts as. A publishable key
  /// without a session token minted for `studio-embedded` naming a user, a
  /// token minted for another surface included, is refused with **401**.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<admin_schema.Preferences, core.Map<core.String, core.Object?>?>
  >
  patchMyPreferences({
    required admin_schema.PreferencesUpdateParams body,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    patchMyPreferencesDeclaration,
    decodeData: admin_schema.Preferences.fromJson,
    decodeMetadata: wire.openMapOrNull,
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    options: options,
  );

  /// Accept an invitation.
  ///
  /// Accepts an invitation waiting for the user the session token names, which
  /// makes them a member of the organization with the role it grants, and
  /// answers the membership. The invitation is consumed: it leaves
  /// `getMyInvitations` and `getOrganizationInvitations`, and the person is
  /// listed by `getOrganizationMembers` from then on.
  /// - Only the invited person accepts. An invitation is theirs when it was
  ///   made to an address their account has verified, and is to the key's
  ///   organization. Any other identifier is a 404: an invitation to an address
  ///   the account has not verified, another person's, one already answered,
  ///   withdrawn or lapsed, and one that names nothing all answer alike.
  /// - It takes no seat. The invitation has held its seat since it was made, so
  ///   accepting is never refused for the organization's seats.
  /// - The session token the person used before joining needs no replacing: it
  ///   acts as the member, in the role granted, from the next request.
  /// - Accepting consumes the invitation, so the same request sent again is a
  ///   404 and changes nothing, unless it carries the first request's
  ///   `Idempotency-Key`, which answers it with the first one's 200.
  ///
  /// Requires a publishable key with the `studio-embedded` scope AND a session
  /// token minted for `studio-embedded` naming a user, the invited person, whom
  /// the request acts as. A publishable key without a session token minted for
  /// `studio-embedded` naming a user, a token minted for another surface
  /// included, is refused with **401**.
  ///
  /// `idempotencyKey` is the `Idempotency-Key` every attempt of the call sends:
  /// the caller's own, which makes two of its calls one write, or one the
  /// client draws once.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<admin_schema.Membership, core.Map<core.String, core.Object?>?>
  >
  postMyInvitationAccept({
    required core.String invitation_id,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    postMyInvitationAcceptDeclaration,
    decodeData: admin_schema.Membership.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'invitation_id': invitation_id},
    idempotencyKey: idempotencyKey,
    options: options,
  );
}

/// Returns the accessor `AdminUsers` over [caller], the transport every one of
/// its operations is called through.
AdminUsers adminUsersOf(OperationCaller caller) => AdminUsers._(caller);
