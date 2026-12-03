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

import 'package:mountaya_client/src/transport/contracts/operation_caller.dart' as transport;

import 'get_organization_publishable_keys_sort.dart';
import 'publishable_key_scope.dart';

/// The query of `getOrganizationPublishableKeys`, one property to a parameter.
final class GetOrganizationPublishableKeysQuery
    implements transport.PagedQuery<GetOrganizationPublishableKeysQuery> {
  /// Creates the query from the parameters it is given.
  const GetOrganizationPublishableKeysQuery({
    this.cursor,
    this.limit,
    this.scope,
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

  /// Keep only the keys given this scope. It reads the scopes a key carries,
  /// not the ones they include, so a key carrying `studio-embedded`, `tiles`
  /// and `data` is not kept for `publishing`.
  final PublishableKeyScope? scope;

  /// The order of the listing, by one field: `created_at` or `name`, ascending,
  /// or either with a leading `-`, descending. Omitted, it is `-created_at`,
  /// the most recently created first. Publishable keys that tie on the field
  /// are ordered by `id`.
  ///
  /// Left out, the server applies the default the contract states.
  final GetOrganizationPublishableKeysSort? sort;

  /// This query with its `cursor` and `limit` replaced, every other parameter
  /// as it is, which is how a walk asks for each page.
  @core.override
  GetOrganizationPublishableKeysQuery withPage({
    required core.String? cursor,
    required core.int limit,
  }) => GetOrganizationPublishableKeysQuery(
    cursor: cursor,
    limit: limit,
    scope: scope,
    sort: sort,
  );

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'cursor': ?cursor,
    'limit': ?limit,
    'scope': ?scope,
    'sort': ?sort,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationPublishableKeysQuery &&
          other.cursor == cursor &&
          other.limit == limit &&
          other.scope == scope &&
          other.sort == sort);

  @core.override
  core.int get hashCode => core.Object.hashAll([cursor, limit, scope, sort]);
}
