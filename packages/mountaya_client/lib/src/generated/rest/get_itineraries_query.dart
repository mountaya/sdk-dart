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
import 'get_itineraries_sort.dart';
import 'itinerary_status.dart';

/// The query of `getItineraries`, one property to a parameter.
final class GetItinerariesQuery
    implements transport.PagedQuery<GetItinerariesQuery> {
  /// Creates the query from the parameters it is given.
  const GetItinerariesQuery({
    this.organization_id,
    this.status,
    this.is_private,
    this.activity_id,
    this.in_collection,
    this.updated_since,
    this.q,
    this.sort,
    this.cursor,
    this.limit,
  });

  /// The organization to list for. It can only be the key's organization, which
  /// is also what the listing covers when this is omitted; any other identifier
  /// is a `403`, whether or not it exists. A personal resource, owned by no
  /// organization, is never listed under a key.
  final core.String? organization_id;

  /// Lists only the itineraries in this publication state: `published` those
  /// with a live publication, `draft` those with none. Omitted, both are
  /// listed. A key alone is served published itineraries only, and so is a key
  /// with a session token minted without `user_id`, so `draft` lists nothing
  /// under either.
  final ItineraryStatus? status;

  /// `true` lists only private items and `false` only public ones; omitted,
  /// both are listed. It narrows and never widens: what a credential lists is
  /// still decided by the read tiers in this document's introduction, so a key
  /// without a session token naming a member lists no private item whatever
  /// this says.
  final core.bool? is_private;

  /// Lists only the itineraries of this activity, one `getActivities` lists.
  final core.String? activity_id;

  /// `true` lists only the itineraries filed in at least one collection this
  /// credential lists, and `false` only those filed in none of them. Omitted,
  /// both are listed. A key alone lists the organization's public collections
  /// only, and so does a key with a session token minted without `user_id`, so
  /// under either an itinerary filed only in a private collection counts as
  /// filed in none.
  final core.bool? in_collection;

  /// Lists only what changed at or after this instant, compared with each
  /// item's `updated_at`. With `sort=updated_at`, it is how a client picks up
  /// what changed since its last read without walking the whole listing.
  final core.DateTime? updated_since;

  /// Lists only the items whose `name` contains this text, compared without
  /// regard to case. 1 to 100 characters; leading and trailing whitespace is
  /// ignored.
  final core.String? q;

  /// The order the listing is served in, one key: `updated_at` and `created_at`
  /// order by those timestamps and `name` by the itinerary's name, ascending,
  /// and a leading `-` reverses the order. Omitted, the most recently changed
  /// comes first (`-updated_at`). Ties on the key break on `id`, so the order
  /// is total and the same from one page to the next.
  ///
  /// Left out, the server applies the default the contract states.
  final GetItinerariesSort? sort;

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

  /// This query with its `cursor` and `limit` replaced, every other parameter
  /// as it is, which is how a walk asks for each page.
  @core.override
  GetItinerariesQuery withPage({
    required core.String? cursor,
    required core.int limit,
  }) => GetItinerariesQuery(
    organization_id: organization_id,
    status: status,
    is_private: is_private,
    activity_id: activity_id,
    in_collection: in_collection,
    updated_since: updated_since,
    q: q,
    sort: sort,
    cursor: cursor,
    limit: limit,
  );

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'organization_id': ?organization_id,
    'status': ?status,
    'is_private': ?is_private,
    'activity_id': ?activity_id,
    'in_collection': ?in_collection,
    'updated_since': ?wire.orNull(updated_since, wire.writeDateTime),
    'q': ?q,
    'sort': ?sort,
    'cursor': ?cursor,
    'limit': ?limit,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetItinerariesQuery &&
          other.organization_id == organization_id &&
          other.status == status &&
          other.is_private == is_private &&
          other.activity_id == activity_id &&
          other.in_collection == in_collection &&
          other.updated_since == updated_since &&
          other.q == q &&
          other.sort == sort &&
          other.cursor == cursor &&
          other.limit == limit);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    organization_id,
    status,
    is_private,
    activity_id,
    in_collection,
    updated_since,
    q,
    sort,
    cursor,
    limit,
  ]);
}
