// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../transport/contracts/operation_caller.dart' as transport;
import '../wire.dart' as wire;
import 'get_collections_sort.dart';

/// The query of `getCollections`, one property to a parameter.
final class GetCollectionsQuery
    implements transport.PagedQuery<GetCollectionsQuery> {
  /// Creates the query from the parameters it is given.
  const GetCollectionsQuery({
    this.cursor,
    this.limit,
    this.organization_id,
    this.itinerary_id,
    this.zone_id,
    this.is_private,
    this.updated_since,
    this.q,
    this.sort,
  });

  /// Where the page starts: the `next_cursor` the previous page reported at
  /// `extensions.metadata.pagination`, sent back unchanged. Omitted, the
  /// listing starts at its first item.
  ///
  /// A cursor is opaque: it is not an offset and not an identifier, and a
  /// client never builds or edits one, and it is never longer than 1024
  /// characters. It is bound to the operation that issued it, to its filters
  /// and its `sort`, and to the scope it listed, such as the organization or
  /// the collection in the path or the key's own organization. On
  /// `getItineraries`, `getZones` and `getCollections`, whose scope
  /// `organization_id` may leave implicit, it is bound as well to the tier of
  /// the credential it was issued to, a key alone (or with a session token
  /// minted without `user_id`, which reads as one) or a key with a session
  /// token naming a member. The next page is asked for the same way. A cursor
  /// sent to another operation, with different filters, a different `sort`,
  /// another scope or, on those three, another tier of credential, or altered
  /// in any way, is a `400` at `["request", "query", "cursor"]`. On every
  /// listing, each page applies the read tier of the credential that asks for
  /// it. Paging is by position in the sort order rather than by count, so an
  /// item whose sort key does not change is never skipped or served twice,
  /// whatever is created or deleted between two pages.
  @core.override
  final core.String? cursor;

  /// How many items one page holds, between 1 and 100; 50 when omitted, on
  /// every listing that pages. `extensions.metadata.pagination.limit` reports
  /// the size the page was served at. A page shorter than `limit` is not how
  /// the end is told: the end is a `next_cursor` of `null`. The page is cut
  /// after authorization, so it never widens what a caller can read.
  ///
  /// Left out, the server applies the default the contract states.
  @core.override
  final core.int? limit;

  /// The organization to list for. It can only be the key's organization, which
  /// is also what the listing covers when this is omitted; any other identifier
  /// is a `403`, whether or not it exists. A personal resource, owned by no
  /// organization, is never listed under a key.
  final core.String? organization_id;

  /// Lists only the collections holding this itinerary. An identifier that
  /// names nothing this credential can view lists nothing, the same answer as
  /// an itinerary no collection holds.
  final core.String? itinerary_id;

  /// Lists only the collections holding this zone. An identifier that names
  /// nothing this credential can view lists nothing, the same answer as a zone
  /// no collection holds.
  final core.String? zone_id;

  /// `true` lists only private items and `false` only public ones; omitted,
  /// both are listed. It narrows and never widens: what a credential lists is
  /// still decided by the read tiers in this document's introduction, so a key
  /// without a session token naming a member lists no private item whatever
  /// this says.
  final core.bool? is_private;

  /// Lists only what changed at or after this instant, compared with each
  /// item's `updated_at`. With `sort=updated_at`, it is how a client picks up
  /// what changed since its last read without walking the whole listing.
  final core.DateTime? updated_since;

  /// Lists only the items whose `name` contains this text, compared without
  /// regard to case. 1 to 100 characters; leading and trailing whitespace is
  /// ignored.
  final core.String? q;

  /// The order the listing is served in, by one key: `updated_at`, `created_at`
  /// or `name`, ascending as written and descending with a leading `-`.
  /// `-updated_at` when omitted, so the collection changed last comes first.
  /// Ties break on `id`, so no two items share a place in the order, and a page
  /// boundary never falls between two that compare equal.
  ///
  /// Left out, the server applies the default the contract states.
  final GetCollectionsSort? sort;

  /// This query with its `cursor` and `limit` replaced, every other parameter
  /// as it is, which is how a walk asks for each page.
  @core.override
  GetCollectionsQuery withPage({
    required core.String? cursor,
    required core.int limit,
  }) => GetCollectionsQuery(
    cursor: cursor,
    limit: limit,
    organization_id: organization_id,
    itinerary_id: itinerary_id,
    zone_id: zone_id,
    is_private: is_private,
    updated_since: updated_since,
    q: q,
    sort: sort,
  );

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'cursor': ?cursor,
    'limit': ?limit,
    'organization_id': ?organization_id,
    'itinerary_id': ?itinerary_id,
    'zone_id': ?zone_id,
    'is_private': ?is_private,
    'updated_since': ?wire.orNull(updated_since, wire.writeDateTime),
    'q': ?q,
    'sort': ?sort,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetCollectionsQuery &&
          other.cursor == cursor &&
          other.limit == limit &&
          other.organization_id == organization_id &&
          other.itinerary_id == itinerary_id &&
          other.zone_id == zone_id &&
          other.is_private == is_private &&
          other.updated_since == updated_since &&
          other.q == q &&
          other.sort == sort);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    cursor,
    limit,
    organization_id,
    itinerary_id,
    zone_id,
    is_private,
    updated_since,
    q,
    sort,
  ]);
}
