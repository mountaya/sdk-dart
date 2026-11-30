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

/// Input for a reverse geocoding query.
final class ReverseGeocodeInput {
  /// Creates a `ReverseGeocodeInput` from the properties it is given.
  const ReverseGeocodeInput({
    required this.point,
    this.language,
    this.radiusMeters,
    this.limit,
    this.layers,
    this.categories,
  });

  /// [longitude, latitude] anchor point to reverse-geocode: exactly two
  /// numbers, in range (VALIDATION_FAILED at ["input", "point"] otherwise).
  /// Example: [6.8712, 45.9231] for Chamonix.
  final core.List<core.double> point;

  /// Language of the returned names. Only EN and FR are localized; any other
  /// language reads English. Defaults to English when omitted.
  final Language? language;

  /// Maximum search radius in meters around the anchor point. Must be between 1
  /// and 5000.
  final core.int? radiusMeters;

  /// Maximum number of places to return. Must be between 1 and 50; defaults to
  /// 1, since a reverse lookup asks which single place a coordinate falls in.
  final core.int? limit;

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

  /// Reads a `ReverseGeocodeInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ReverseGeocodeInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return ReverseGeocodeInput(
      point: wire.field(map, 'point', wire.listOf(wire.number)),
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      radiusMeters: wire.fieldOrNull(map, 'radiusMeters', wire.integer),
      limit: wire.fieldOrNull(map, 'limit', wire.integer),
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
    'point': point,
    'language': ?language,
    'radiusMeters': ?radiusMeters,
    'limit': ?limit,
    'layers': ?layers,
    'categories': ?categories?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ReverseGeocodeInput &&
          wire.same(other.point, point) &&
          other.language == language &&
          other.radiusMeters == radiusMeters &&
          other.limit == limit &&
          wire.same(other.layers, layers) &&
          other.categories == categories);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(point),
    language,
    radiusMeters,
    limit,
    wire.hashOf(layers),
    categories,
  ]);
}
