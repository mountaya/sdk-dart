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

import '../wire.dart' as wire;
import 'zone_feature.dart';
import 'zone_level.dart';
import 'zone_mode.dart';
import 'zone_source.dart';

/// Parameters for creating a new zone annotation.
final class ZoneCreateParams {
  /// Creates a `ZoneCreateParams` from the properties it is given.
  const ZoneCreateParams({
    this.description,
    this.end_at,
    this.geojson,
    required this.is_private,
    required this.level,
    required this.mode,
    required this.name,
    this.organization_id,
    this.source,
    this.start_at,
  });

  /// Free-text description of the zone, at most 100 characters as sent, stored
  /// with leading and trailing whitespace trimmed. Omit it, or send one that
  /// trims to nothing, to create the zone without one.
  final core.String? description;

  /// End of the temporal validity window. Optional and not nullable: omit it
  /// for a zone with no expiration. One earlier than `start_at` is a `400`
  /// naming `end_at`.
  final core.DateTime? end_at;

  /// The area of a zone drawn by hand. Provide exactly one of `geojson` or
  /// `source`. An `id` on the feature becomes the zone's id; one that another
  /// zone already has is a `409`.
  ///
  /// The ring rules stated on `GeoJSONPolygon` are enforced here. A ring whose
  /// ends differ, a ring of fewer than four positions, a polygon carrying no
  /// ring, and a position outside the angle ranges the feature's `geometry`
  /// states are each a `400` naming the ring or position at fault, and so is an
  /// area of more than 10,000 positions in total, naming `geojson`. An outline
  /// one meridian or one parallel crosses more than 512 times, every ring
  /// counted, is too intricate to be stored, and one that is not a valid
  /// polygon, in degrees as sent or once projected to Web Mercator, as a map
  /// draws it (a ring that crosses itself or another ring, a ring that touches
  /// itself, or a hole outside its shell), is refused too: each is a `400`
  /// naming `geojson.geometry`, without saying where.
  final ZoneFeature? geojson;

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

  /// How the zone's area is drawn or computed. A zone given a `source` must be
  /// `polygon`; any other mode beside a `source` is a 400.
  final ZoneMode mode;

  /// Display name of the zone, at most 30 characters as sent, and at least 2
  /// once leading and trailing whitespace is trimmed. Refused with a `409` when
  /// another zone in the organization already carries it. Names are compared
  /// exactly after trimming, case included, so `Alps` and `alps` are two
  /// different names. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// Identifier of the organization that will own the zone. It must be the
  /// key's organization; omitted, it is that organization.
  final core.String? organization_id;

  /// Provenance inputs for a computed zone. Provide exactly one of `geojson` or
  /// `source`; when `source` is given the zone's polygon is computed from these
  /// inputs and the source is kept, so the zone can be refreshed by sending it
  /// again on an update. An area computed from the source is held to every rule
  /// a drawn one is, its 10,000 positions included, and one that breaks any is
  /// a `400` naming `source`, and nothing is created.
  ///
  /// Optional and not nullable: send it for a computed zone, or leave it out
  /// and send `geojson`. The update operation types the same field nullable,
  /// because there `null` detaches an existing source and keeps the computed
  /// area as it stands.
  final ZoneSource? source;

  /// Start of the temporal validity window. Optional and not nullable: omit it
  /// for a zone that is active immediately.
  final core.DateTime? start_at;

  /// Reads a `ZoneCreateParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZoneCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneCreateParams(
      description: wire.fieldOrNull(map, 'description', wire.string),
      end_at: wire.fieldOrNull(map, 'end_at', wire.dateTime),
      geojson: wire.fieldOrNull(map, 'geojson', ZoneFeature.fromJson),
      is_private: wire.field(map, 'is_private', wire.boolean),
      level: wire.field(map, 'level', ZoneLevel.fromJson),
      mode: wire.field(map, 'mode', ZoneMode.fromJson),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
      source: wire.fieldOrNull(map, 'source', ZoneSource.fromJson),
      start_at: wire.fieldOrNull(map, 'start_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'description': ?description,
    'end_at': ?wire.orNull(end_at, wire.writeDateTime),
    'geojson': ?geojson?.toJson(),
    'is_private': is_private,
    'level': level,
    'mode': mode,
    'name': name,
    'organization_id': ?organization_id,
    'source': ?source?.toJson(),
    'start_at': ?wire.orNull(start_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneCreateParams &&
          other.description == description &&
          other.end_at == end_at &&
          other.geojson == geojson &&
          other.is_private == is_private &&
          other.level == level &&
          other.mode == mode &&
          other.name == name &&
          other.organization_id == organization_id &&
          other.source == source &&
          other.start_at == start_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    description,
    end_at,
    geojson,
    is_private,
    level,
    mode,
    name,
    organization_id,
    source,
    start_at,
  ]);
}
