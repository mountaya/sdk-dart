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

import '../wire.dart' as wire;
import 'collection_count.dart';
import 'organization_role.dart';
import 'relation_to_user.dart';
import 'tile_source.dart';

/// A collection grouping itineraries and zones for shared access and map
/// rendering, as it appears to the calling credential: the collection itself,
/// what it contains, the `role` the request carries in the organization that
/// owns it, and the tile sources that render its contents on a map.
///
/// `role` is an ORGANIZATION role, not a per-collection grant. A read made with
/// a publishable key or a share token reports the read-only floor `viewer`,
/// because neither holds a membership; the response to a write reports the role
/// of the user the session token names.
final class Collection {
  /// Creates a `Collection` from the properties it is given.
  const Collection({
    required this.count,
    required this.created_at,
    required this.created_by,
    required this.description,
    required this.etag,
    required this.id,
    required this.is_private,
    required this.name,
    required this.organization_id,
    required this.role,
    required this.sources,
    required this.updated_at,
  });

  /// How many itineraries and zones the collection holds, whoever asks: a
  /// member the caller cannot see is counted all the same, so walking a member
  /// listing to its end can yield fewer than this.
  final CollectionCount count;

  /// Timestamp of the collection's creation.
  final core.DateTime created_at;

  /// The user who created the collection. It is the author rather than the last
  /// editor, and it does not move when another member edits the collection.
  final RelationToUser created_by;

  /// Free-text description of the collection. Null when it has none.
  final core.String? description;

  /// The version of everything a read of this collection returns, the one the
  /// `ETag` of that read carries, opaque and compared whole. It moves on every
  /// write that changes the read, its contents included: an itinerary or a zone
  /// added, removed or moved. Send it as `If-Match` to make a write to the
  /// collection conditional.
  final core.String etag;

  /// Unique identifier of the collection.
  final core.String id;

  /// Whether the collection is private. A private collection is reached only
  /// with the key of the organization that owns it, so a private personal
  /// collection, owned by no organization, is reached by no key. A public
  /// collection is readable by id, read-only, with any publishable key that
  /// knows its identifier, and it is listed only in its own organization's
  /// listings. A share token reaches only what its link names, and reaches the
  /// collection it names whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization.
  final core.bool is_private;

  /// Display name of the collection.
  final core.String name;

  /// Identifier of the organization that owns this collection. Null for a
  /// personal collection, made from an individual account and owned by no
  /// organization.
  final core.String? organization_id;

  /// The role this request carries in the organization that owns the
  /// collection, not a property of the collection: `viewer` on a read made with
  /// a publishable key or a share token, neither of which holds a membership,
  /// and on a write's response the role of the user the session token names.
  /// Offer edit controls from the role of the member who will act.
  final OrganizationRole role;

  /// Tile sources available for rendering this collection on a map.
  final core.List<TileSource> sources;

  /// When the collection itself last changed. Every `patchCollection` moves it,
  /// even one that changes nothing, while adding, removing or reordering its
  /// itineraries and zones never does. Always present: it equals `created_at`
  /// until the first patch.
  final core.DateTime updated_at;

  /// Reads a `Collection` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Collection fromJson(core.Object? json) {
    final map = wire.object(json);
    return Collection(
      count: wire.field(map, 'count', CollectionCount.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      description: wire.fieldOrNull(map, 'description', wire.string),
      etag: wire.field(map, 'etag', wire.string),
      id: wire.field(map, 'id', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      role: wire.field(map, 'role', OrganizationRole.fromJson),
      sources: wire.field(map, 'sources', wire.listOf(TileSource.fromJson)),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': count.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'description': description,
    'etag': etag,
    'id': id,
    'is_private': is_private,
    'name': name,
    'organization_id': organization_id,
    'role': role,
    'sources': [for (final e0 in sources) e0.toJson()],
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Collection &&
          other.count == count &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.description == description &&
          other.etag == etag &&
          other.id == id &&
          other.is_private == is_private &&
          other.name == name &&
          other.organization_id == organization_id &&
          other.role == role &&
          wire.same(other.sources, sources) &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    count,
    created_at,
    created_by,
    description,
    etag,
    id,
    is_private,
    name,
    organization_id,
    role,
    wire.hashOf(sources),
    updated_at,
  ]);
}
