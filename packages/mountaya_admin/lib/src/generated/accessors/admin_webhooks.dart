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

import 'dart:core' as core;

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/pagination/pagination.dart';
import 'package:mountaya_client/src/transport/contracts/operation_caller.dart';
import 'package:mountaya_client/src/transport/contracts/operation_declaration.dart';
import 'package:mountaya_client/src/transport/contracts/request_options.dart';
import 'package:mountaya_client/src/transport/contracts/response.dart';

import '../../../admin_schema.dart' as admin_schema;

/// The facts of `deleteOrganizationWebhookEndpoint` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration
deleteOrganizationWebhookEndpointDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'deleteOrganizationWebhookEndpoint',
  method: 'DELETE',
  path:
      '/v1/organizations/{organization_id}/webhook-endpoints/{webhook_endpoint_id}',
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
  isConditional: true,
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 403, 404, 409, 412, 429, 500, 504],
  tasks: ['organization.webhook_endpoint.delete'],
  successHeaders: {
    200: ['Idempotent-Replayed', 'X-Request-Id'],
  },
);

/// The facts of `getOrganizationWebhookDeliveries` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationWebhookDeliveriesDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationWebhookDeliveries',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/webhook-deliveries',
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
      pagination: PaginationDeclaration(sort: []),
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `getOrganizationWebhookDelivery` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration
getOrganizationWebhookDeliveryDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getOrganizationWebhookDelivery',
  method: 'GET',
  path: '/v1/organizations/{organization_id}/webhook-deliveries/{delivery_id}',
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

/// The facts of `getOrganizationWebhookEndpoint` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration
getOrganizationWebhookEndpointDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getOrganizationWebhookEndpoint',
  method: 'GET',
  path:
      '/v1/organizations/{organization_id}/webhook-endpoints/{webhook_endpoint_id}',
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
    200: ['ETag', 'X-Request-Id'],
  },
);

/// The facts of `getOrganizationWebhookEndpoints` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationWebhookEndpointsDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationWebhookEndpoints',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/webhook-endpoints',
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
      pagination: PaginationDeclaration(sort: []),
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `getOrganizationWebhookEvent` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationWebhookEventDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationWebhookEvent',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/webhook-events/{event_id}',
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

/// The facts of `getOrganizationWebhookEvents` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationWebhookEventsDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationWebhookEvents',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/webhook-events',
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
      pagination: PaginationDeclaration(sort: []),
      success: SuccessKind.envelope,
      successStatuses: [200],
      errorStatuses: [400, 401, 403, 404, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `getOrganizationWebhookHealth` the transport reads at request
/// time, as `sdk/model.json` states them.
const OperationDeclaration getOrganizationWebhookHealthDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getOrganizationWebhookHealth',
      method: 'GET',
      path: '/v1/organizations/{organization_id}/webhook-health',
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

/// The facts of `getWebhookEventTypes` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getWebhookEventTypesDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'getWebhookEventTypes',
      method: 'GET',
      path: '/v1/webhook-event-types',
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
      errorStatuses: [400, 401, 403, 429, 500, 504],
      tasks: [],
      successHeaders: {
        200: ['X-Request-Id'],
      },
    );

/// The facts of `patchOrganizationWebhookEndpoint` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration
patchOrganizationWebhookEndpointDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'patchOrganizationWebhookEndpoint',
  method: 'PATCH',
  path:
      '/v1/organizations/{organization_id}/webhook-endpoints/{webhook_endpoint_id}',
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
  isConditional: true,
  success: SuccessKind.envelope,
  successStatuses: [200],
  errorStatuses: [400, 401, 403, 404, 409, 412, 413, 429, 500, 504],
  tasks: ['organization.webhook_endpoint.update'],
  successHeaders: {
    200: ['ETag', 'Idempotent-Replayed', 'X-Request-Id'],
  },
);

/// The facts of `postOrganizationWebhookDelivery` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration postOrganizationWebhookDeliveryDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'postOrganizationWebhookDelivery',
      method: 'POST',
      path: '/v1/organizations/{organization_id}/webhook-deliveries',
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
      successStatuses: [202],
      errorStatuses: [400, 401, 403, 404, 409, 413, 429, 500, 504],
      tasks: [
        'organization.webhook_delivery.resend',
        'organization.webhook_delivery.test',
        'organization.webhook_delivery.redeliver',
      ],
      successHeaders: {
        202: ['Idempotent-Replayed', 'X-Request-Id'],
      },
    );

/// The facts of `postOrganizationWebhookEndpoint` the transport reads at
/// request time, as `sdk/model.json` states them.
const OperationDeclaration postOrganizationWebhookEndpointDeclaration =
    OperationDeclaration(
      surface: Surface.rest,
      operationId: 'postOrganizationWebhookEndpoint',
      method: 'POST',
      path: '/v1/organizations/{organization_id}/webhook-endpoints',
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
      tasks: ['organization.webhook_endpoint.create'],
      successHeaders: {
        201: ['ETag', 'Idempotent-Replayed', 'Location', 'X-Request-Id'],
      },
    );

/// The `admin.webhooks` operations of the Map Studio API, one method to an
/// operation.
final class AdminWebhooks {
  /// The operations, each called through the transport handed in.
  const AdminWebhooks._(this._caller);

  final OperationCaller _caller;

  /// Delete a webhook endpoint.
  ///
  /// Deletes an endpoint: nothing is delivered to it from then on, and its
  /// deliveries still retrying end `canceled`. Its deliveries already made stay
  /// readable for the 13 months deliveries are kept, and
  /// `getOrganizationWebhookDeliveries` and `getOrganizationWebhookHealth`
  /// still narrow to it by its identifier. It frees its place under the
  /// organization's `webhook-endpoints` limit.
  /// - Owner or admin only (403 otherwise).
  /// - An endpoint already deleted is a `404`; a delete retried with the first
  ///   one's `Idempotency-Key` is answered its first `200`.
  /// - `If-Match` makes the deletion conditional: send the endpoint's `etag`,
  ///   and an endpoint changed since is refused with `412`, deleting nothing.
  /// - It is limited, together with the organization's other endpoint writes
  ///   this document's introduction lists, to 30 a minute per user and then 300
  ///   a minute per organization; past either, the answer is a `429` carrying
  ///   `Retry-After`, and nothing is done.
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
  /// `ifMatch` is the `etag` the caller read the resource under, or `'*'`, sent
  /// as `If-Match` exactly as given on every attempt, and nothing is sent where
  /// it is `null`.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<Response<core.Object?, core.Map<core.String, core.Object?>?>>
  deleteOrganizationWebhookEndpoint({
    required core.String organization_id,
    required core.String webhook_endpoint_id,
    core.String? idempotencyKey,
    core.String? ifMatch,
    RequestOptions? options,
  }) async => _caller.call(
    deleteOrganizationWebhookEndpointDeclaration,
    decodeData: wire.any,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'webhook_endpoint_id': webhook_endpoint_id,
    },
    idempotencyKey: idempotencyKey,
    ifMatch: ifMatch,
    options: options,
  );

  /// List an organization's webhook deliveries.
  ///
  /// Returns every delivery of the organization's webhook events over the 13
  /// months deliveries are kept: to its endpoints, and the notification emails
  /// its events caused, each with where it stands and its last attempt. An
  /// email delivery names its recipient and its notification, never what the
  /// email said.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - The filters combine: `webhook_endpoint_id` one endpoint, `event_id` one
  ///   event, `destination` endpoints or emails, `outcome` where a delivery
  ///   stands, `failure_class` and `failure_kind` how its last attempt failed,
  ///   `event_type` the type delivered, `trigger_id` the deliveries one resend,
  ///   test or redelivery started, and `start_at` and `end_at` when the
  ///   deliveries started: a delivery is listed by its first attempt, wherever
  ///   its later ones fall.
  /// - The listing is paged, 50 deliveries a page unless `limit` says
  ///   otherwise, the most recently started first. Send the page's
  ///   `next_cursor` back as `cursor` for the next one; the last page reports
  ///   `next_cursor: null`.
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
    Response<core.List<admin_schema.WebhookDelivery>, rest_schema.ListMetadata>
  >
  getOrganizationWebhookDeliveries({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookDeliveriesQuery query =
        const admin_schema.GetOrganizationWebhookDeliveriesQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookDeliveriesDeclaration,
    decodeData: wire.listOf(admin_schema.WebhookDelivery.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getOrganizationWebhookDeliveries` answers, one row at a
  /// time, requesting a page only once the rows before it were handed on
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
  core.Stream<admin_schema.WebhookDelivery>
  walkGetOrganizationWebhookDeliveries({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookDeliveriesQuery query =
        const admin_schema.GetOrganizationWebhookDeliveriesQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getOrganizationWebhookDeliveriesDeclaration,
    decodeRow: admin_schema.WebhookDelivery.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Retrieve a webhook delivery with its attempts.
  ///
  /// Returns one delivery with every attempt made of it: when each was due and
  /// made, how it ended and whose a failure was, and for an endpoint the status
  /// it answered and the first 2 KiB of its answer. A notification email's
  /// delivery names its recipient and its notification, never what the email
  /// said.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - A delivery is kept 13 months; one older is a `404`.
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
      admin_schema.WebhookDeliveryWithAttempts,
      core.Map<core.String, core.Object?>?
    >
  >
  getOrganizationWebhookDelivery({
    required core.String organization_id,
    required core.String delivery_id,
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookDeliveryDeclaration,
    decodeData: admin_schema.WebhookDeliveryWithAttempts.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'delivery_id': delivery_id,
    },
    options: options,
  );

  /// Retrieve a webhook endpoint.
  ///
  /// Returns one of the organization's webhook endpoints, as
  /// `getOrganizationWebhookEndpoints` lists it. Its secret is never answered.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - The answer's `ETag` is the endpoint's `etag`. Send it as `If-Match` on
  ///   `patchOrganizationWebhookEndpoint` or
  ///   `deleteOrganizationWebhookEndpoint` to make the change conditional on
  ///   nobody having changed the endpoint since.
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
    Response<admin_schema.WebhookEndpoint, core.Map<core.String, core.Object?>?>
  >
  getOrganizationWebhookEndpoint({
    required core.String organization_id,
    required core.String webhook_endpoint_id,
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookEndpointDeclaration,
    decodeData: admin_schema.WebhookEndpoint.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'webhook_endpoint_id': webhook_endpoint_id,
    },
    options: options,
  );

  /// List an organization's webhook endpoints.
  ///
  /// Returns the organization's webhook endpoints, enabled and disabled, each
  /// with the event types it is sent, its status and when its run of failed
  /// deliveries began. A secret is never answered:
  /// `postOrganizationWebhookEndpoint` answers it once.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - The listing is paged, 50 endpoints a page unless `limit` says otherwise,
  ///   oldest first. An organization holds 2 unless its agreement says
  ///   otherwise, 6 at most, so one page holds them all. Send the page's
  ///   `next_cursor` back as `cursor` for the next one; the last page reports
  ///   `next_cursor: null`.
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
    Response<core.List<admin_schema.WebhookEndpoint>, rest_schema.ListMetadata>
  >
  getOrganizationWebhookEndpoints({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookEndpointsQuery query =
        const admin_schema.GetOrganizationWebhookEndpointsQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookEndpointsDeclaration,
    decodeData: wire.listOf(admin_schema.WebhookEndpoint.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getOrganizationWebhookEndpoints` answers, one row at a
  /// time, requesting a page only once the rows before it were handed on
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
  core.Stream<admin_schema.WebhookEndpoint>
  walkGetOrganizationWebhookEndpoints({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookEndpointsQuery query =
        const admin_schema.GetOrganizationWebhookEndpointsQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getOrganizationWebhookEndpointsDeclaration,
    decodeRow: admin_schema.WebhookEndpoint.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Retrieve a webhook event with its deliveries.
  ///
  /// Returns one webhook event, the envelope its deliveries carried, with the
  /// deliveries made of it: one per endpoint it was sent to, per notification
  /// email it caused, and per resend or redelivery since, each with its last
  /// attempt.
  /// - `delivery_count` is how many deliveries were made of the event, and
  ///   `deliveries` carries them all up to 100. Past that it carries the 100
  ///   most recently started: `getOrganizationWebhookDeliveries` pages every
  ///   one of them by `event_id`.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - An event is kept 13 months; one older is a `404`.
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
      admin_schema.WebhookEventWithDeliveries,
      core.Map<core.String, core.Object?>?
    >
  >
  getOrganizationWebhookEvent({
    required core.String organization_id,
    required core.String event_id,
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookEventDeclaration,
    decodeData: admin_schema.WebhookEventWithDeliveries.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id, 'event_id': event_id},
    options: options,
  );

  /// List an organization's webhook events.
  ///
  /// Returns every public webhook event recorded in the organization over the
  /// 13 months events are kept, whether or not an endpoint was sent it: what
  /// its members' acts and Mountaya recorded, before any endpoint subscribes.
  /// Each is the envelope a delivery carries, exactly. It is how a receiver
  /// that was down past the retries reconciles: list from the last event it
  /// processed, and redeliver or read what it missed.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - The filters combine. `type` keeps one type and `family` every type of
  ///   one family; `related_object_id` the events about one object;
  ///   `request_id` the events one API request recorded, by the `X-Request-Id`
  ///   its answer carried; `actor_type` and `actor_user_id` who made the
  ///   change; `delivery_outcome` the events with at least one delivery
  ///   standing so; `start_at` and `end_at` when they were recorded.
  /// - The listing is paged, 50 events a page unless `limit` says otherwise,
  ///   the most recent first. Send the page's `next_cursor` back as `cursor`
  ///   for the next one; the last page reports `next_cursor: null`.
  /// - An event is listed within seconds of its change.
  ///   `getOrganizationWebhookEvent` reads one with its deliveries.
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
    Response<core.List<admin_schema.WebhookEvent>, rest_schema.ListMetadata>
  >
  getOrganizationWebhookEvents({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookEventsQuery query =
        const admin_schema.GetOrganizationWebhookEventsQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookEventsDeclaration,
    decodeData: wire.listOf(admin_schema.WebhookEvent.fromJson),
    decodeMetadata: rest_schema.ListMetadata.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    options: options,
  );

  /// Walks the listing `getOrganizationWebhookEvents` answers, one row at a
  /// time, requesting a page only once the rows before it were handed on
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
  core.Stream<admin_schema.WebhookEvent> walkGetOrganizationWebhookEvents({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookEventsQuery query =
        const admin_schema.GetOrganizationWebhookEventsQuery(),
    core.int pageSize = PageWalk.defaultPageSize,
    core.int? maxPages,
    RequestOptions? options,
  }) => _caller.walk(
    getOrganizationWebhookEventsDeclaration,
    decodeRow: admin_schema.WebhookEvent.fromJson,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    pageSize: pageSize,
    maxPages: maxPages,
    options: options,
  );

  /// Retrieve the reliability of an organization's webhooks.
  ///
  /// Returns how reliably the organization's webhook events were delivered over
  /// a window: as totals, as a series of hours or days, and one line per
  /// destination. It keeps Mountaya's service availability apart from each
  /// endpoint's success, since every failed attempt is classed as the
  /// receiver's or as Mountaya's.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the
  ///   organization, and is a 403 otherwise.
  /// - `window` asks for the last 24 hours or 7 days, an hour at a time, or the
  ///   last 30 days, a day at a time, ending at the hour the request is
  ///   answered in. Omitted with no range, it is `24h`.
  /// - `start_at` and `end_at` ask for a range instead, at most 92 days within
  ///   the 13 months deliveries are kept: an hour at a time up to 7 days, a day
  ///   at a time beyond. `window` beside either is a `400`.
  /// - `webhook_endpoint_id` narrows the report to one endpoint; omitted, it
  ///   covers every endpoint and the notification emails, each a destination
  ///   line of its own.
  /// - `availability` is Mountaya's: the share of the attempts due that were
  ///   made on schedule with no failure of Mountaya's. The success rates are
  ///   the endpoints': how often a delivery succeeded at its first attempt, and
  ///   at any.
  /// - The figures are a series over the window, not a listing, so they are not
  ///   paged.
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
    Response<admin_schema.WebhookHealth, core.Map<core.String, core.Object?>?>
  >
  getOrganizationWebhookHealth({
    required core.String organization_id,
    admin_schema.GetOrganizationWebhookHealthQuery query =
        const admin_schema.GetOrganizationWebhookHealthQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getOrganizationWebhookHealthDeclaration,
    decodeData: admin_schema.WebhookHealth.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    query: query.toJson(),
    options: options,
  );

  /// List the public webhook event types.
  ///
  /// Returns every public webhook event type with its family and what records
  /// it: the members of `WebhookEventType`, which an endpoint's
  /// `enabled_events` names. The catalog is the same for every organization,
  /// and this document's `webhooks` describes each type's payload.
  /// - A session token minted for `api` without `user_id` is asked for no
  ///   member role on this read; one minted for `studio-embedded` without
  ///   `user_id` is the `401` a key alone gets. One that names a user is
  ///   answered only while that user holds the owner or admin role in the key's
  ///   organization, and is a 403 otherwise.
  /// - The catalog is a set of a size Mountaya decides, so it is not paged.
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
      core.List<admin_schema.WebhookEventCatalogEntry>,
      core.Map<core.String, core.Object?>?
    >
  >
  getWebhookEventTypes({RequestOptions? options}) async => _caller.call(
    getWebhookEventTypesDeclaration,
    decodeData: wire.listOf(admin_schema.WebhookEventCatalogEntry.fromJson),
    decodeMetadata: wire.openMapOrNull,
    options: options,
  );

  /// Update a webhook endpoint.
  ///
  /// Changes an endpoint's URL, description, event types or status. Each field
  /// is optional and an omitted one keeps its value; `enabled_events` is
  /// replaced whole. An empty object changes nothing and answers the endpoint
  /// as it stands.
  /// - Owner or admin only (403 otherwise).
  /// - `url` and `enabled_events` are held to the rules of a new endpoint's,
  ///   and refused the same way.
  /// - `status` `disabled` stops every delivery to the endpoint, the ones still
  ///   retrying included, which end `canceled`. `enabled` starts them again
  ///   from the next event recorded, and clears `failing_since`; the events
  ///   recorded while it was disabled are not sent on their own, and
  ///   `postOrganizationWebhookDelivery` redelivers those of the last 30 days.
  /// - The secret is not changed here.
  /// - `If-Match` makes the change conditional: send the endpoint's `etag`, and
  ///   an endpoint changed since is refused with `412`, changing nothing.
  /// - It is limited, together with the organization's other endpoint writes
  ///   this document's introduction lists, to 30 a minute per user and then 300
  ///   a minute per organization; past either, the answer is a `429` carrying
  ///   `Retry-After`, and nothing is done.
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
  /// `ifMatch` is the `etag` the caller read the resource under, or `'*'`, sent
  /// as `If-Match` exactly as given on every attempt, and nothing is sent where
  /// it is `null`.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<admin_schema.WebhookEndpoint, core.Map<core.String, core.Object?>?>
  >
  patchOrganizationWebhookEndpoint({
    required core.String organization_id,
    required core.String webhook_endpoint_id,
    required admin_schema.WebhookEndpointUpdateParams body,
    core.String? idempotencyKey,
    core.String? ifMatch,
    RequestOptions? options,
  }) async => _caller.call(
    patchOrganizationWebhookEndpointDeclaration,
    decodeData: admin_schema.WebhookEndpoint.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {
      'organization_id': organization_id,
      'webhook_endpoint_id': webhook_endpoint_id,
    },
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    ifMatch: ifMatch,
    options: options,
  );

  /// Resend an event, send a test event, or redeliver an endpoint's events.
  ///
  /// Starts deliveries to one of the organization's endpoints, which run after
  /// the answer. The body names the endpoint and exactly one of three things:
  /// - `event_id`, a resend: one event recorded in the last 30 days, delivered
  ///   again on the delivery schedule, whether or not the endpoint was sent it
  ///   the first time.
  /// - `test`, a test: a test event of the type named, its payload this
  ///   contract's example for the type with an `id` of its own, delivered once
  ///   without retries. It is recorded nowhere else and listed by no
  ///   `getOrganizationWebhookEvents`.
  /// - `since`, a redelivery: every event recorded from that instant on, at
  ///   most 30 days ago, whose type the endpoint is sent, delivered again
  ///   oldest first at a paced rate. Use it after an outage outlasted the
  ///   retries, or after enabling an endpoint again, from the `failing_since`
  ///   the endpoint carried before it was enabled. One redelivery runs at a
  ///   time for an endpoint.
  ///
  /// Each delivery it starts carries the answer's `id` as `trigger_id`, and is
  /// read as any other.
  /// - Owner or admin only (403 otherwise).
  /// - A disabled endpoint is a `409`: enable it first. A redelivery asked
  ///   while another to the same endpoint still runs is a `409` coded
  ///   `REDELIVERY_IN_PROGRESS`, naming the one running. An event older than 30
  ///   days, or a `since` further back or still to come, is a `400` naming it.
  /// - It is limited to 30 a minute per user and then 300 a minute per
  ///   organization, and a redelivery to 10 an hour per user and 30 an hour per
  ///   organization besides; past any of them, the answer is a `429` carrying
  ///   `Retry-After`.
  /// - A request sent again with its `Idempotency-Key` starts nothing twice.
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
      admin_schema.WebhookDeliveryTrigger,
      core.Map<core.String, core.Object?>?
    >
  >
  postOrganizationWebhookDelivery({
    required core.String organization_id,
    required admin_schema.WebhookDeliveryCreateParams body,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    postOrganizationWebhookDeliveryDeclaration,
    decodeData: admin_schema.WebhookDeliveryTrigger.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    options: options,
  );

  /// Create a webhook endpoint.
  ///
  /// Creates an endpoint Mountaya delivers the organization's webhook events
  /// to: every event of a type its `enabled_events` names, from the next one
  /// recorded on, signed with a secret of its own, answered here once. A create
  /// sent twice without an `Idempotency-Key` makes two endpoints; with one, the
  /// second is not answered the first one's endpoint, since that answer carried
  /// the secret and is never kept: it is the `409` coded
  /// `IDEMPOTENCY_ANSWER_UNAVAILABLE`. A create sent again with the key, after
  /// the first failed with a `5xx` once the endpoint was made, is that `409`
  /// too, whose `extensions.metadata.location` names the endpoint made,
  /// `/v1/organizations/{organization_id}/webhook-endpoints/{webhook_endpoint_id}`.
  /// This API answers a secret once: an owner or an admin reads that endpoint's
  /// again in Mountaya's web application, or deletes it and creates another.
  /// - Owner or admin only (403 otherwise).
  /// - `url` is `https`, written in printable ASCII, at most 2048 characters,
  ///   with no credentials before its host and no fragment, its host, port
  ///   included, at most 259 characters; and that host resolves to a public
  ///   address: a private, loopback or link-local one is a `400` naming `url`,
  ///   and so is one Mountaya cannot resolve. A redirect is never followed.
  /// - `enabled_events` names types, families followed by `.*`, or `*`. A type
  ///   or a family the contract does not publish is a `400` naming its
  ///   position; `getWebhookEventTypes` lists them.
  /// - An organization holds 2 endpoints, enabled and disabled, unless its
  ///   agreement says otherwise, 6 at most: one more is refused at
  ///   `webhook-endpoints`, a `429` coded `LIMIT_REACHED` with no
  ///   `Retry-After`. Delete one first, or agree a higher limit. An
  ///   organization whose limit was lowered below what it holds keeps its
  ///   endpoints, and creates none until it holds fewer than the limit.
  /// - It is limited, together with the organization's other endpoint writes
  ///   this document's introduction lists, to 30 a minute per user and then 300
  ///   a minute per organization; past either, the answer is a `429` carrying
  ///   `Retry-After`, and nothing is done.
  /// - Mountaya delivers each event at least once, in no promised order,
  ///   retrying a failed attempt for about 72 hours. This document's
  ///   introduction says how a delivery is signed, retried and recorded.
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
      admin_schema.WebhookEndpointWithSecret,
      core.Map<core.String, core.Object?>?
    >
  >
  postOrganizationWebhookEndpoint({
    required core.String organization_id,
    required admin_schema.WebhookEndpointCreateParams body,
    core.String? idempotencyKey,
    RequestOptions? options,
  }) async => _caller.call(
    postOrganizationWebhookEndpointDeclaration,
    decodeData: admin_schema.WebhookEndpointWithSecret.fromJson,
    decodeMetadata: wire.openMapOrNull,
    pathParameters: {'organization_id': organization_id},
    body: JsonBody(body.toJson()),
    idempotencyKey: idempotencyKey,
    options: options,
  );
}

/// Returns the accessor `AdminWebhooks` over [caller], the transport every one
/// of its operations is called through.
AdminWebhooks adminWebhooksOf(OperationCaller caller) =>
    AdminWebhooks._(caller);
