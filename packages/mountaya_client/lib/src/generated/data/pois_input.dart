// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'buffered_area_input.dart';
import 'language.dart';
import 'poi_category.dart';

/// Input for a points-of-interest query.
final class PoisInput {
  /// Creates a `PoisInput` from the properties it is given.
  const PoisInput({
    this.bbox,
    this.buffered,
    required this.categories,
    this.language,
    this.limit,
  });

  /// [minLongitude, minLatitude, maxLongitude, maxLatitude] bounding box to
  /// restrict the search area: exactly four values, each minimum strictly below
  /// its maximum, and each axis spanning at most 90 degrees. Mutually exclusive
  /// with buffered: sending both is VALIDATION_FAILED at ["input", "bbox"]. [0,
  /// 0, 0, 0] and an empty list both mean no box.
  final core.List<core.double>? bbox;

  /// Polyline or polygon geometry expanded by a buffer in meters. Mutually
  /// exclusive with bbox. POIs are returned only when within the buffer and
  /// annotated with their distance to the geometry.
  ///
  /// A buffered area is asked as the bounding box around it, which the geocoder
  /// ranks and caps at `limit` before the buffer is applied: along a long or
  /// diagonal line, most of that box lies outside the buffer, and the answer
  /// can hold fewer POIs than the area does. Ask for the buffered area in
  /// shorter parts to cover it in full.
  final BufferedAreaInput? buffered;

  /// POI categories to include. Required. Between 1 and 20 categories.
  final core.List<POICategory> categories;

  /// Language used to bias the result names. Defaults to English when omitted.
  /// Only EN and FR are localized; any other language reads English.
  final Language? language;

  /// Maximum number of POIs to return. Must be between 1 and 50; defaults to
  /// 50, the ceiling itself, because a POI sweep of an area is normally wanted
  /// whole.
  final core.int? limit;

  /// Reads a `PoisInput` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static PoisInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return PoisInput(
      bbox: wire.fieldOrNull(map, 'bbox', wire.listOf(wire.number)),
      buffered: wire.fieldOrNull(map, 'buffered', BufferedAreaInput.fromJson),
      categories: wire.field(
        map,
        'categories',
        wire.listOf(POICategory.fromJson),
      ),
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      limit: wire.fieldOrNull(map, 'limit', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'bbox': ?bbox,
    'buffered': ?buffered?.toJson(),
    'categories': categories,
    'language': ?language,
    'limit': ?limit,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PoisInput &&
          wire.same(other.bbox, bbox) &&
          other.buffered == buffered &&
          wire.same(other.categories, categories) &&
          other.language == language &&
          other.limit == limit);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(bbox),
    buffered,
    wire.hashOf(categories),
    language,
    limit,
  ]);
}
