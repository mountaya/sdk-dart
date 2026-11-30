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
import 'geocode_layer.dart';
import 'language.dart';
import 'place_categories_input.dart';

/// Input for a forward geocoding query.
final class GeocodeInput {
  /// Creates a `GeocodeInput` from the properties it is given.
  const GeocodeInput({
    required this.query,
    this.language,
    this.limit,
    this.focus,
    this.bbox,
    this.layers,
    this.categories,
  });

  /// User-typed search text. Must be between 1 and 200 characters after
  /// trimming (VALIDATION_FAILED at ["input", "query"] otherwise). Example:
  /// "Chamonix" or "Mont Blanc".
  final core.String query;

  /// Language of the returned names. Only EN and FR are localized; any other
  /// language reads English. Defaults to English when omitted.
  final Language? language;

  /// Maximum number of places to return. Must be between 1 and 50; defaults to
  /// 10. Omitting it returns at most the default rather than everything.
  final core.int? limit;

  /// [longitude, latitude] center used to bias ranking toward nearby results:
  /// exactly two numbers, in range. [0, 0] and an empty list both mean no
  /// focus. Example: [6.8712, 45.9231] to bias results around Chamonix.
  final core.List<core.double>? focus;

  /// [minLongitude, minLatitude, maxLongitude, maxLatitude] bounding box to
  /// restrict the search area: exactly four values, each minimum strictly below
  /// its maximum, and each axis spanning at most 90 degrees. [0, 0, 0, 0] and
  /// an empty list both mean no box.
  final core.List<core.double>? bbox;

  /// Layers to restrict results to, at most 10. When omitted, all layers are
  /// eligible. Like `categories`, it runs on the places the geocoder returned
  /// for `limit`, so it can leave fewer than `limit`, or none, even where more
  /// places of those layers exist: POSTCODE does not narrow the geocoder's own
  /// search, and POI and NATURAL narrow it only to the one set both belong to.
  /// Raise `limit` when a narrow filter leaves too few.
  final core.List<GeocodeLayer>? layers;

  /// Boolean-per-category filter applied to the geocoded place output. When
  /// omitted, every category is allowed. It runs on the places the geocoder
  /// returned for `limit`, so it can leave fewer than `limit`.
  final PlaceCategoriesInput? categories;

  /// Reads a `GeocodeInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static GeocodeInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return GeocodeInput(
      query: wire.field(map, 'query', wire.string),
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      limit: wire.fieldOrNull(map, 'limit', wire.integer),
      focus: wire.fieldOrNull(map, 'focus', wire.listOf(wire.number)),
      bbox: wire.fieldOrNull(map, 'bbox', wire.listOf(wire.number)),
      layers: wire.fieldOrNull(
        map,
        'layers',
        wire.listOf(GeocodeLayer.fromJson),
      ),
      categories: wire.fieldOrNull(
        map,
        'categories',
        PlaceCategoriesInput.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'query': query,
    'language': ?language,
    'limit': ?limit,
    'focus': ?focus,
    'bbox': ?bbox,
    'layers': ?layers,
    'categories': ?categories?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GeocodeInput &&
          other.query == query &&
          other.language == language &&
          other.limit == limit &&
          wire.same(other.focus, focus) &&
          wire.same(other.bbox, bbox) &&
          wire.same(other.layers, layers) &&
          other.categories == categories);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    query,
    language,
    limit,
    wire.hashOf(focus),
    wire.hashOf(bbox),
    wire.hashOf(layers),
    categories,
  ]);
}
