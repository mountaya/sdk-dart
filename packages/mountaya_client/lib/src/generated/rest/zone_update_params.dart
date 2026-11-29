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

/// Parameters for updating an existing zone. Only provided fields are updated.
final class ZoneUpdateParams {
  /// Creates a `ZoneUpdateParams` from the properties it is given.
  ///
  /// `description`, `end_at`, `source` and `start_at` are setters, assigned in
  /// a cascade after the type is built.
  ZoneUpdateParams({
    this.geojson,
    this.is_private,
    this.level,
    this.mode,
    this.name,
  });

  /// Free-text description of the zone, at most 100 characters as sent, stored
  /// with leading and trailing whitespace trimmed. Omit to keep the current
  /// value; `null`, or a value that trims to nothing, clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get description => _description?.value;

  /// Assigns `description`, `null` included, which is then sent.
  set description(core.String? value) =>
      _description = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _description;

  /// End of the temporal validity window. Omit to keep the current value;
  /// `null` removes the expiration. The window a request leaves must not end
  /// before it starts: an `end_at` earlier than the resulting `start_at`, sent
  /// or kept, is a `400` naming `end_at`.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.DateTime? get end_at => _end_at?.value;

  /// Assigns `end_at`, `null` included, which is then sent.
  set end_at(core.DateTime? value) =>
      _end_at = wire.Assigned<core.DateTime?>(value);

  wire.Assigned<core.DateTime?>? _end_at;

  /// Replacement area, which replaces the stored one wholesale rather than
  /// merging into it. Optional and not nullable: omit it to keep the current
  /// area. Sent on a sourced zone, it replaces the computed area and detaches
  /// the source. Mutually exclusive with `source` in the same request.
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
  /// than at the next publish. Omit to keep the current value.
  final core.bool? is_private;

  /// How serious the zone is, which is what a renderer picks its styling from.
  /// It carries no access meaning: a zone is visible or not by `is_private` and
  /// its publication, never by its level. Optional and not nullable: omit it to
  /// keep the current level.
  final ZoneLevel? level;

  /// How the area sent beside it was drawn or computed, which a client reopens
  /// the zone in. Optional and not nullable: omit it to keep the current mode.
  /// It describes an area, so it is sent with one: beside `geojson` any mode is
  /// taken, beside a `source` only `polygon` is, and a `mode` sent with
  /// neither, or another mode beside a `source`, is a `400` naming `mode`. A
  /// zone reshaped into a shape of another kind is sent the new kind's mode
  /// with its `geojson`.
  final ZoneMode? mode;

  /// Display name of the zone, at most 30 characters as sent, and at least 2
  /// once leading and trailing whitespace is trimmed. Optional and not
  /// nullable: omit it to keep the current name. Refused with a `409` when
  /// another zone in the organization already carries it; names are compared
  /// exactly after trimming, case included, so `Alps` and `alps` are two
  /// different names. Sending its current name again is not a conflict. A name
  /// is one line: a tab, a line break or a line separator between two of its
  /// characters is a `400`, and one at either end is trimmed with the
  /// whitespace there.
  final core.String? name;

  /// Provenance inputs for a computed zone. When provided, the zone's polygon
  /// is recomputed from these inputs and replaces the geometry, which is how a
  /// computed zone is refreshed. Only a zone whose `mode`, sent or kept, is
  /// `polygon` takes one: on any other mode it is a `400` naming `source`. Omit
  /// it to keep the current source; `null` detaches it and keeps the current
  /// area as it stands. Mutually exclusive with `geojson` in the same request.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  ZoneSource? get source => _source?.value;

  /// Assigns `source`, `null` included, which is then sent.
  set source(ZoneSource? value) => _source = wire.Assigned<ZoneSource?>(value);

  wire.Assigned<ZoneSource?>? _source;

  /// Start of the temporal validity window. Omit to keep the current value;
  /// `null` makes the zone active immediately.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.DateTime? get start_at => _start_at?.value;

  /// Assigns `start_at`, `null` included, which is then sent.
  set start_at(core.DateTime? value) =>
      _start_at = wire.Assigned<core.DateTime?>(value);

  wire.Assigned<core.DateTime?>? _start_at;

  /// Reads a `ZoneUpdateParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZoneUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = ZoneUpdateParams(
      geojson: wire.fieldOrNull(map, 'geojson', ZoneFeature.fromJson),
      is_private: wire.fieldOrNull(map, 'is_private', wire.boolean),
      level: wire.fieldOrNull(map, 'level', ZoneLevel.fromJson),
      mode: wire.fieldOrNull(map, 'mode', ZoneMode.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
    );
    if (map.containsKey('description')) {
      result.description = wire.fieldOrNull(map, 'description', wire.string);
    }
    if (map.containsKey('end_at')) {
      result.end_at = wire.fieldOrNull(map, 'end_at', wire.dateTime);
    }
    if (map.containsKey('source')) {
      result.source = wire.fieldOrNull(map, 'source', ZoneSource.fromJson);
    }
    if (map.containsKey('start_at')) {
      result.start_at = wire.fieldOrNull(map, 'start_at', wire.dateTime);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_description case final assigned?) 'description': assigned.value,
    if (_end_at case final assigned?)
      'end_at': wire.orNull(assigned.value, wire.writeDateTime),
    'geojson': ?geojson?.toJson(),
    'is_private': ?is_private,
    'level': ?level,
    'mode': ?mode,
    'name': ?name,
    if (_source case final assigned?) 'source': assigned.value?.toJson(),
    if (_start_at case final assigned?)
      'start_at': wire.orNull(assigned.value, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneUpdateParams &&
          other._description == _description &&
          other._end_at == _end_at &&
          other.geojson == geojson &&
          other.is_private == is_private &&
          other.level == level &&
          other.mode == mode &&
          other.name == name &&
          other._source == _source &&
          other._start_at == _start_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    _description,
    _end_at,
    geojson,
    is_private,
    level,
    mode,
    name,
    _source,
    _start_at,
  ]);
}
