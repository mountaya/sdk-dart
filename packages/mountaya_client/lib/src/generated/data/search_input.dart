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
import 'language.dart';
import 'place_categories_input.dart';
import 'poi_category.dart';
import 'search_targets_input.dart';

/// Input for the unified search query.
final class SearchInput {
  /// Creates a `SearchInput` from the properties it is given.
  const SearchInput({
    required this.query,
    this.language,
    this.limit,
    this.focus,
    this.bbox,
    this.activity,
    required this.targets,
    this.pois,
    this.categories,
    this.verifyWays,
  });

  /// User-typed search text, at most 200 characters after trimming. Every
  /// target except pois also needs at least one character once trimmed; the
  /// pois target accepts an empty query and lists POIs of the requested
  /// categories.
  final core.String query;

  /// Language of the names the places, pois and ways targets return. Only EN
  /// and FR are localized; any other language reads English. The itineraries,
  /// collections and zones targets ignore it and return names as they were
  /// written. Defaults to English when omitted.
  final Language? language;

  /// Per-target maximum number of results. Must be between 1 and 50; defaults
  /// to 8. The cap applies to each enabled target independently, so the whole
  /// result can hold up to `limit` × the number of enabled targets, which is
  /// why the default is small. Omitting it caps each target at the default
  /// rather than returning everything. A value outside the range is refused by
  /// every enabled target, each in its own `errors` entry.
  final core.int? limit;

  /// [longitude, latitude] center used to bias ranking toward nearby results
  /// for the places, pois, and ways targets: exactly two numbers, in range, or
  /// the request fails with VALIDATION_FAILED at ["input", "focus"]. [0, 0] and
  /// an empty list both mean no focus.
  final core.List<core.double>? focus;

  /// [minLongitude, minLatitude, maxLongitude, maxLatitude] bounding box used
  /// to restrict the search area for the places, pois, and ways targets. [0, 0,
  /// 0, 0] and an empty list both mean no box; any count other than four fails
  /// the request with VALIDATION_FAILED at ["input", "bbox"]. Each of those
  /// three targets also requires values in range, each minimum strictly below
  /// its maximum and each axis spanning at most 90 degrees, and reports a box
  /// that breaks those rules in `errors`.
  final core.List<core.double>? bbox;

  /// Activity slug used to filter the ways target: a way the activity cannot
  /// use is left out, and the order of the rest is unchanged. Ignored unless
  /// targets.ways = true.
  final ActivitySlug? activity;

  /// Per-target enable flags. Every field defaults to false; at least one must
  /// be true for the query to execute work. When no flag is true, an empty
  /// result is returned and no usage is recorded, so the request counts toward
  /// neither the monthly allowance nor an invoice, though it still counts
  /// toward the per-minute rate limit.
  final SearchTargetsInput targets;

  /// Optional POI categories filter applied to the pois target. When omitted,
  /// every category is searched. Ignored unless targets.pois = true.
  final core.List<POICategory>? pois;

  /// Optional boolean-per-category filter applied to the places target. When
  /// omitted, every category is allowed. Ignored unless targets.places = true.
  final PlaceCategoriesInput? categories;

  /// Opt-in to routing-graph verification for the ways target. When true, each
  /// candidate way is cross-checked against the same geometry analysis
  /// `analyzeGeometry` performs, and an activity for which that analysis finds
  /// a stretch it cannot classify is dropped from the way's
  /// `activityCompatible`. An activity that could not be checked is kept: a way
  /// with no polyline, an analysis that failed, or an activity with no surface
  /// analysis, such as the winter ones. Materially increases latency; ignored
  /// unless targets.ways = true.
  final core.bool? verifyWays;

  /// Reads a `SearchInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SearchInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return SearchInput(
      query: wire.field(map, 'query', wire.string),
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      limit: wire.fieldOrNull(map, 'limit', wire.integer),
      focus: wire.fieldOrNull(map, 'focus', wire.listOf(wire.number)),
      bbox: wire.fieldOrNull(map, 'bbox', wire.listOf(wire.number)),
      activity: wire.fieldOrNull(map, 'activity', ActivitySlug.fromJson),
      targets: wire.field(map, 'targets', SearchTargetsInput.fromJson),
      pois: wire.fieldOrNull(map, 'pois', wire.listOf(POICategory.fromJson)),
      categories: wire.fieldOrNull(
        map,
        'categories',
        PlaceCategoriesInput.fromJson,
      ),
      verifyWays: wire.fieldOrNull(map, 'verifyWays', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'query': query,
    'language': ?language,
    'limit': ?limit,
    'focus': ?focus,
    'bbox': ?bbox,
    'activity': ?activity,
    'targets': targets.toJson(),
    'pois': ?pois,
    'categories': ?categories?.toJson(),
    'verifyWays': ?verifyWays,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SearchInput &&
          other.query == query &&
          other.language == language &&
          other.limit == limit &&
          wire.same(other.focus, focus) &&
          wire.same(other.bbox, bbox) &&
          other.activity == activity &&
          other.targets == targets &&
          wire.same(other.pois, pois) &&
          other.categories == categories &&
          other.verifyWays == verifyWays);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    query,
    language,
    limit,
    wire.hashOf(focus),
    wire.hashOf(bbox),
    activity,
    targets,
    wire.hashOf(pois),
    categories,
    verifyWays,
  ]);
}
