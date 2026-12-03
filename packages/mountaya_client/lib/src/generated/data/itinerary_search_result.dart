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
import 'activity_slug.dart';
import 'matched_field.dart';

/// A lightweight itinerary reference returned by the itineraries target.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ItinerarySearchResult {
  /// Creates an `ItinerarySearchResult` from the properties it is given.
  const ItinerarySearchResult({
    this.id,
    this.name,
    this.description,
    this.distance,
    this.ascent,
    this.activitySlug,
    this.start,
    this.bounds,
    this.isPrivate,
    this.organizationId,
    this.score,
    this.matchedField,
  });

  /// Itinerary identifier.
  final core.String? id;

  /// Display name of the itinerary.
  final core.String? name;

  /// Free-text description of the itinerary. Null when it has none.
  final core.String? description;

  /// Total distance across all of the itinerary's segments, in meters (the sum
  /// of each segment's current distance); null when no segment contributes a
  /// distance value (e.g. the itinerary has no segments).
  final core.double? distance;

  /// Total elevation gain across all of the itinerary's segments, in meters
  /// (the sum of each segment's current ascent); null when no segment
  /// contributes an ascent value (e.g. the itinerary has no segments).
  final core.int? ascent;

  /// Itinerary activity slug; null when no activity is assigned.
  final ActivitySlug? activitySlug;

  /// Representative start coordinate as [longitude, latitude]; null when not
  /// available.
  final core.List<core.double>? start;

  /// Itinerary bounding box as [minLongitude, minLatitude, maxLongitude,
  /// maxLatitude]; null when not available.
  final core.List<core.double>? bounds;

  /// Whether the itinerary is private. A private itinerary is served only to a
  /// key of the organization that owns it; no other organization's key reaches
  /// it, even with its id. A public one ('anyone with the link') is also served
  /// by id to any other organization's key, as last published, but is never
  /// listed in another organization's search results.
  final core.bool? isPrivate;

  /// Identifier of the organization that owns this itinerary. Null for a
  /// personal itinerary, made from an individual account and owned by no
  /// organization.
  final core.String? organizationId;

  /// Relevance rank over the itinerary's name and description, always greater
  /// than 0, higher being a better match; a match in the name weighs twice one
  /// in the description. It orders the itineraries section of ONE response and
  /// nothing more. The value comes from whichever of two ranking passes
  /// produced the match: a full-text rank, which is unbounded above though in
  /// practice below 1, or, when the full-text pass matches nothing and the
  /// query is at least two characters long, a fuzzy similarity of the name
  /// alone, between 0.3 and 1, the match then being in the name (`matchedField`
  /// is `NAME`). The two scales differ, so a score is not comparable across
  /// responses, across targets, or against a fixed threshold.
  final core.double? score;

  /// Field that produced the match.
  final MatchedField? matchedField;

  /// Reads an `ItinerarySearchResult` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItinerarySearchResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItinerarySearchResult(
      id: wire.fieldOrNull(map, 'id', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      ascent: wire.fieldOrNull(map, 'ascent', wire.integer),
      activitySlug: wire.fieldOrNull(
        map,
        'activitySlug',
        ActivitySlug.fromJson,
      ),
      start: wire.fieldOrNull(map, 'start', wire.listOf(wire.number)),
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
    'distance': ?distance,
    'ascent': ?ascent,
    'activitySlug': ?activitySlug,
    'start': ?start,
    'bounds': ?bounds,
    'isPrivate': ?isPrivate,
    'organizationId': ?organizationId,
    'score': ?score,
    'matchedField': ?matchedField,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySearchResult &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.distance == distance &&
          other.ascent == ascent &&
          other.activitySlug == activitySlug &&
          wire.same(other.start, start) &&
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
    distance,
    ascent,
    activitySlug,
    wire.hashOf(start),
    wire.hashOf(bounds),
    isPrivate,
    organizationId,
    score,
    matchedField,
  ]);
}
