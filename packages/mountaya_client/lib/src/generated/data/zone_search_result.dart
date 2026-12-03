// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'matched_field.dart';
import 'zone_level.dart';
import 'zone_mode.dart';

/// A lightweight zone reference returned by the zones target. A zone matches on
/// its name or its description, and `matchedField` says which.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ZoneSearchResult {
  /// Creates a `ZoneSearchResult` from the properties it is given.
  const ZoneSearchResult({
    this.id,
    this.name,
    this.description,
    this.level,
    this.mode,
    this.point,
    this.bounds,
    this.isPrivate,
    this.organizationId,
    this.score,
    this.matchedField,
  });

  /// Zone identifier.
  final core.String? id;

  /// Display name of the zone.
  final core.String? name;

  /// Free-text description of the zone. Null when it has none.
  final core.String? description;

  /// How serious the zone is, which is what a renderer picks its styling from.
  /// It carries no access meaning.
  final ZoneLevel? level;

  /// How the zone's area was drawn or computed. A zone computed from a source
  /// is POLYGON.
  final ZoneMode? mode;

  /// Representative coordinate as [longitude, latitude]; null when not
  /// available.
  final core.List<core.double>? point;

  /// Zone bounding box as [minLongitude, minLatitude, maxLongitude,
  /// maxLatitude]; null when not available.
  final core.List<core.double>? bounds;

  /// Whether the zone is private. A private zone is served only to a key of the
  /// organization that owns it; no other organization's key reaches it, even
  /// with its id. A public one is also served by id to any other organization's
  /// key, as last published, but is never listed in another organization's
  /// search results.
  final core.bool? isPrivate;

  /// Identifier of the organization that owns this zone. Null for a personal
  /// zone, made from an individual account and owned by no organization.
  final core.String? organizationId;

  /// Relevance rank over the zone's name and description, always greater than
  /// 0, higher being a better match; a match in the name weighs twice one in
  /// the description. It orders the zones section of ONE response and nothing
  /// more. The value comes from whichever of two ranking passes produced the
  /// match: a full-text rank, which is unbounded above though in practice below
  /// 1, or, when the full-text pass matches nothing and the query is at least
  /// two characters long, a fuzzy similarity of the name alone, between 0.3 and
  /// 1, the match then being in the name (`matchedField` is `NAME`). The two
  /// scales differ, so a score is not comparable across responses, across
  /// targets, or against a fixed threshold.
  final core.double? score;

  /// Field that produced the match.
  final MatchedField? matchedField;

  /// Reads a `ZoneSearchResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZoneSearchResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneSearchResult(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      level: wire.fieldOrNull(map, 'level', ZoneLevel.fromJson),
      mode: wire.fieldOrNull(map, 'mode', ZoneMode.fromJson),
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      bounds: wire.fieldOrNull(map, 'bounds', wire.listOf(wire.number)),
      isPrivate: wire.fieldOrNull(map, 'isPrivate', wire.boolean),
      organizationId: wire.fieldOrNull(map, 'organizationId', wire.string),
      score: wire.fieldOrNull(map, 'score', wire.number),
      matchedField: wire.fieldOrNull(
        map,
        'matchedField',
        MatchedField.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'name': ?name,
    'description': ?description,
    'level': ?level,
    'mode': ?mode,
    'point': ?point,
    'bounds': ?bounds,
    'isPrivate': ?isPrivate,
    'organizationId': ?organizationId,
    'score': ?score,
    'matchedField': ?matchedField,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneSearchResult &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.level == level &&
          other.mode == mode &&
          wire.same(other.point, point) &&
          wire.same(other.bounds, bounds) &&
          other.isPrivate == isPrivate &&
          other.organizationId == organizationId &&
          other.score == score &&
          other.matchedField == matchedField);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    name,
    description,
    level,
    mode,
    wire.hashOf(point),
    wire.hashOf(bounds),
    isPrivate,
    organizationId,
    score,
    matchedField,
  ]);
}
