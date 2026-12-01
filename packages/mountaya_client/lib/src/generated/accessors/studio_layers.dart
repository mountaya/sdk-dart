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

/// The facts of `getLayers` the transport reads at request time, as
/// `sdk/model.json` states them.
const OperationDeclaration getLayersDeclaration = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getLayers',
  method: 'GET',
  path: '/v1/layers',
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
  errorStatuses: [400, 401, 402, 403, 404, 429, 500, 504],
  tasks: [],
  successHeaders: {
    200: ['Cache-Control', 'X-Request-Id'],
  },
);

/// The `studio.layers` operations of the Map Studio API, one method to an
/// operation.
final class StudioLayers {
  /// The operations, each called through the transport handed in.
  const StudioLayers._(this._caller);

  final OperationCaller _caller;

  /// List terrains, overlays, and the zone layer.
  ///
  /// Returns the map layer catalog: the terrain base maps (satellite among
  /// them), the grouped overlay layers (for example slopes), the elevation
  /// raster the terrains are shaded from, and the two layers that draw
  /// itineraries and zones. Which overlay groups it carries follows the studio
  /// scope the optional `organization_id` names. Under a publishable key or a
  /// share token it may name only the credential's own organization and changes
  /// nothing, and the overlays a map draws there are the ones the
  /// organization's overlay allowlist admits, to which the Tile API holds every
  /// overlay tile. From Mountaya's web application it chooses between the
  /// person's own space and an organization they are a member of, as its
  /// description states, and the catalog lists every overlay in either, the
  /// ones the Tile API does not draw in that scope included.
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
  /// draws its map from the same catalog an embed does. A map drawn with the
  /// Tile API alone reads the same catalog from the Tile API, `getTileLayers`,
  /// under the `tiles` scope and without Map Publishing; that one lists only
  /// the overlays the organization's overlay allowlist admits.
  ///
  /// `options` overrides what one call may of the client's configuration.
  core.Future<
    Response<rest_schema.Layers, core.Map<core.String, core.Object?>?>
  >
  getLayers({
    rest_schema.GetLayersQuery query = const rest_schema.GetLayersQuery(),
    RequestOptions? options,
  }) async => _caller.call(
    getLayersDeclaration,
    decodeData: rest_schema.Layers.fromJson,
    decodeMetadata: wire.openMapOrNull,
    query: query.toJson(),
    options: options,
  );
}

/// Returns the accessor `StudioLayers` over [caller], the transport every one
/// of its operations is called through.
StudioLayers studioLayersOf(OperationCaller caller) => StudioLayers._(caller);
