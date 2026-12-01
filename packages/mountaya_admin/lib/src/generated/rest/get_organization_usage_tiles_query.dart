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

import 'usage_tile_resource_type.dart';

/// The query of `getOrganizationUsageTiles`, one property to a parameter.
final class GetOrganizationUsageTilesQuery {
  /// Creates the query from the parameters it is given.
  const GetOrganizationUsageTilesQuery({
    this.start_at,
    this.end_at,
    this.used_publishable_key,
    this.resource_type,
    this.resource_id,
  });

  /// First day to report, inclusive, as a UTC calendar day. Omitted together
  /// with `end_at`, the range is the current month plus the three complete
  /// months before it. Sent alone, the range runs from it to the end of the
  /// current month, or to the day 365 days after it when that comes first. Sent
  /// alone, a `start_at` after the last day of the current month opens no range
  /// and is a `400` with one entry, at `start_at`. A range is at most 366
  /// calendar days, both ends included, so `end_at` is at most 365 days after
  /// `start_at`. A `start_at` after `end_at` is a `400`, and so is a wider
  /// range, with one entry at `start_at` and one at `end_at`.
  final core.String? start_at;

  /// Last day to report, inclusive, as a UTC calendar day. Sent alone, the
  /// range starts on the day 365 days before it, so it spans 366 calendar days,
  /// the most a range may. A wider range, an `end_at` more than 365 days after
  /// `start_at`, is a `400` with one entry at `start_at` and one at `end_at`.
  final core.String? end_at;

  /// Report only the usage that arrived on one publishable key, named by its
  /// `pk_` value. It is spelled `used_publishable_key` rather than
  /// `publishable_key` because the shorter name is how a credential is
  /// presented on a query string, and a filter that collided with it would
  /// change who the request is authenticated as. The `studio-online` and
  /// `share` figures are drawn by pages of Mountaya's web application, under a
  /// key of its own rather than one of the organization's, so a filter on one
  /// of the organization's keys leaves them out.
  final core.String? used_publishable_key;

  /// Report only one kind of resource. The values follow the tile ROUTES rather
  /// than the resources themselves, which is why `itinerary` and `itineraries`
  /// are both here: the first counts one itinerary's own tiles and the second
  /// the aggregate layer covering every itinerary the caller reaches. A request
  /// refused, or failed, before any tile route ran, on the products the
  /// organization's agreement grants, the key's scope or the rate limit, is
  /// recorded under the resource its address names, so each kind reports its
  /// refusals beside its traffic; one for the base map under `terrain`. A
  /// request that names no resource, an address no route serves, an identifier
  /// that does not parse, or an overlay or a terrain the catalog does not list,
  /// is counted nowhere. No Tile API request asks for a payment method, so none
  /// is refused for one. A request refused for its key, its session token or
  /// its calling page is counted nowhere.
  ///
  /// It combines with `resource_id` rather than constraining it. The two are
  /// independent filters, so a pair that names a resource of the other kind is
  /// not a 400: it is a report with nothing in it.
  final UsageTileResourceType? resource_type;

  /// Report only one resource, by its identifier. A `terrain` figure is
  /// recorded under the `id` the layer catalog gives the terrain its address
  /// names, or the elevation raster's own `id`.
  final core.String? resource_id;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'start_at': ?start_at,
    'end_at': ?end_at,
    'used_publishable_key': ?used_publishable_key,
    'resource_type': ?resource_type,
    'resource_id': ?resource_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationUsageTilesQuery &&
          other.start_at == start_at &&
          other.end_at == end_at &&
          other.used_publishable_key == used_publishable_key &&
          other.resource_type == resource_type &&
          other.resource_id == resource_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    start_at,
    end_at,
    used_publishable_key,
    resource_type,
    resource_id,
  ]);
}
