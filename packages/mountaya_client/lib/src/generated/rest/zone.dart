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
import 'relation_to_user.dart';
import 'zone_feature.dart';
import 'zone_level.dart';
import 'zone_mode.dart';
import 'zone_source.dart';
import 'zone_status.dart';

/// A geographic annotation drawn on the map, such as a hazard zone, an
/// information marker, or a custom area.
final class Zone {
  /// Creates a `Zone` from the properties it is given.
  const Zone({
    required this.created_at,
    required this.created_by,
    required this.description,
    required this.end_at,
    required this.etag,
    required this.geojson,
    required this.has_unpublished_changes,
    required this.id,
    required this.is_private,
    required this.level,
    required this.mode,
    required this.name,
    required this.organization_id,
    required this.published_at,
    required this.revision,
    required this.source,
    required this.start_at,
    required this.status,
    required this.updated_at,
  });

  /// Timestamp of the zone's creation.
  final core.DateTime created_at;

  /// The user who created the zone. It is the author rather than the last
  /// editor, and it does not move when another member edits the zone.
  final RelationToUser created_by;

  /// Free-text description of the zone. Null when it has none.
  final core.String? description;

  /// End of the temporal validity window. After this time the zone is not in
  /// force. Null when the zone has no expiration.
  final core.DateTime? end_at;

  /// The version of everything a read of this zone returns, the one the `ETag`
  /// of that read carries, opaque and compared whole. It moves on every write
  /// to the zone and on a publish or unpublish, so a client holding it knows
  /// whether anything it shows is stale. A draft read and a read served the
  /// published snapshot carry different tags. Send it as `If-Match` to make
  /// `patchZone`, `deleteZone`, `postZonePublication` or
  /// `deleteZonePublication` conditional.
  final core.String etag;

  /// The zone's area, as a GeoJSON Feature whose `id` is the zone id. On a
  /// sourced zone this is the polygon the source computed, not the inputs that
  /// produced it; `source` carries those.
  final ZoneFeature geojson;

  /// Whether the draft has been edited since the last publish, so the public
  /// surfaces are serving something older than what the studio shows. Derived
  /// server-side by comparing the zone's updated_at against its latest
  /// publication; read-only and never accepted as an input. Always false while
  /// status is draft.
  ///
  /// The server writes it, and a request never sends it.
  final core.bool has_unpublished_changes;

  /// Unique identifier of the zone.
  final core.String id;

  /// Whether the zone is private. A private zone is reached only with the key
  /// of the organization that owns it, so a private personal zone, owned by no
  /// organization, is reached by no key. A public zone is readable by id,
  /// read-only, by any publishable key, as last published, and it is listed
  /// only in its own organization's listings. A collection's share token
  /// reaches the zones that collection holds whatever this says. Public never
  /// grants editing, which takes a write role in the owning organization.
  /// Privacy is read from the draft, so a change takes effect at once rather
  /// than at the next publish.
  final core.bool is_private;

  /// How serious the zone is, which is what a renderer picks its styling from.
  /// It carries no access meaning: a zone is visible or not by `is_private` and
  /// its publication, never by its level.
  final ZoneLevel level;

  /// How the zone's area was drawn or computed. A zone computed from `source`
  /// is `polygon`.
  final ZoneMode mode;

  /// Display name of the zone.
  final core.String name;

  /// Identifier of the organization that owns this zone. Null for a personal
  /// zone, made from an individual account and owned by no organization.
  final core.String? organization_id;

  /// Timestamp of the zone's live publication, or null when it has none: when
  /// it has never been published, or has been taken down. Derived server-side:
  /// publishing is the only thing that sets it, taking the zone down clears it,
  /// and it is never accepted as an input.
  ///
  /// The server writes it, and a request never sends it.
  final core.DateTime? published_at;

  /// Revision number of the zone, incremented by every `patchZone`, even one
  /// that changes nothing. Publishing and unpublishing leave it where it is. On
  /// a read served the published snapshot it is the publication number instead.
  /// A consumer holding an older copy compares it with the `revision` a change
  /// frame carries; no request takes it.
  final core.int revision;

  /// Provenance of the zone's geometry. Populated for a computed zone and null
  /// for a zone drawn by hand. The polygon is computed from these inputs on
  /// create and recomputed only by a `patchZone` that sends `source`. A
  /// `patchZone` sending `geojson` replaces the area and clears this, one
  /// sending `source: null` clears it and keeps the area, and every other write
  /// keeps both.
  final ZoneSource? source;

  /// Start of the temporal validity window. Before this time the zone is not in
  /// force. Null when the zone is in force at once.
  final core.DateTime? start_at;

  /// Whether the zone is published right now, that is whether it has a live
  /// publication. Derived server-side; read-only and never accepted as an
  /// input. Taking a zone down returns it to `draft`, although its publication
  /// number is kept, so a later publish takes the next one. Note this is
  /// independent of is_private: a draft is invisible on the public surfaces
  /// however public its privacy setting says it is.
  final ZoneStatus status;

  /// When the zone's latest revision was written. Every `patchZone` moves it,
  /// even one that changes nothing. Always present: it equals `created_at`
  /// until the first patch.
  final core.DateTime updated_at;

  /// Reads a `Zone` from the JSON object the contract describes, ignoring every
  /// key it does not declare.
  static Zone fromJson(core.Object? json) {
    final map = wire.object(json);
    return Zone(
      created_at: wire.field(map, 'created_at', wire.dateTime),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      description: wire.fieldOrNull(map, 'description', wire.string),
      end_at: wire.fieldOrNull(map, 'end_at', wire.dateTime),
      etag: wire.field(map, 'etag', wire.string),
      geojson: wire.field(map, 'geojson', ZoneFeature.fromJson),
      has_unpublished_changes: wire.field(
        map,
        'has_unpublished_changes',
        wire.boolean,
      ),
      id: wire.field(map, 'id', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      level: wire.field(map, 'level', ZoneLevel.fromJson),
      mode: wire.field(map, 'mode', ZoneMode.fromJson),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      published_at: wire.fieldOrNull(map, 'published_at', wire.dateTime),
      revision: wire.field(map, 'revision', wire.integer),
      source: wire.fieldOrNull(map, 'source', ZoneSource.fromJson),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
      status: wire.field(map, 'status', ZoneStatus.fromJson),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'created_at': wire.writeDateTime(created_at),
    'created_by': created_by.toJson(),
    'description': description,
    'end_at': wire.orNull(end_at, wire.writeDateTime),
    'etag': etag,
    'geojson': geojson.toJson(),
    'has_unpublished_changes': has_unpublished_changes,
    'id': id,
    'is_private': is_private,
    'level': level,
    'mode': mode,
    'name': name,
    'organization_id': organization_id,
    'published_at': wire.orNull(published_at, wire.writeDateTime),
    'revision': revision,
    'source': source?.toJson(),
    'start_at': wire.orNull(start_at, wire.writeDateTime),
    'status': status,
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Zone &&
          other.created_at == created_at &&
          other.created_by == created_by &&
          other.description == description &&
          other.end_at == end_at &&
          other.etag == etag &&
          other.geojson == geojson &&
          other.has_unpublished_changes == has_unpublished_changes &&
          other.id == id &&
          other.is_private == is_private &&
          other.level == level &&
          other.mode == mode &&
          other.name == name &&
          other.organization_id == organization_id &&
          other.published_at == published_at &&
          other.revision == revision &&
          other.source == source &&
          other.start_at == start_at &&
          other.status == status &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    created_at,
    created_by,
    description,
    end_at,
    etag,
    geojson,
    has_unpublished_changes,
    id,
    is_private,
    level,
    mode,
    name,
    organization_id,
    published_at,
    revision,
    source,
    start_at,
    status,
    updated_at,
  ]);
}
