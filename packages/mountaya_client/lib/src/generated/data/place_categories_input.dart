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

/// Boolean-per-category filter applied to geocoded place output. Each field
/// defaults to true, so omitting the input yields raw geocoder results, which
/// is useful for agentic workflows and third-party API consumers. An
/// interactive map UI flips categories to false to drop ones it does not want
/// surfaced.
final class PlaceCategoriesInput {
  /// Creates a `PlaceCategoriesInput` from the properties it is given.
  const PlaceCategoriesInput({
    this.populatedPlace,
    this.administrativeArea,
    this.country,
    this.naturalFeature,
    this.transitStation,
    this.amenity,
    this.address,
    this.other,
  });

  /// Include populated places like cities, towns, villages, hamlets, and
  /// suburbs. Defaults to true.
  final core.bool? populatedPlace;

  /// Include administrative boundaries like regions, counties, departments,
  /// districts, and localities. Defaults to true.
  final core.bool? administrativeArea;

  /// Include country-level results such as France or Switzerland. Defaults to
  /// true.
  final core.bool? country;

  /// Include natural features like mountain peaks, lakes, glaciers, rivers, and
  /// forests. Defaults to true.
  final core.bool? naturalFeature;

  /// Include transit stations like train stations, bus terminals, airports, and
  /// cable car stations. Defaults to true.
  final core.bool? transitStation;

  /// Include amenities like cafes, restaurants, shops, tourist attractions, and
  /// leisure venues. Defaults to true.
  final core.bool? amenity;

  /// Include addresses like streets, house numbers, and postcodes. Defaults to
  /// true.
  final core.bool? address;

  /// Include the catch-all bucket for places that do not fit any of the other
  /// categories. Defaults to true.
  final core.bool? other;

  /// Reads a `PlaceCategoriesInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PlaceCategoriesInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return PlaceCategoriesInput(
      populatedPlace: wire.fieldOrNull(map, 'populatedPlace', wire.boolean),
      administrativeArea: wire.fieldOrNull(
        map,
        'administrativeArea',
        wire.boolean,
      ),
      country: wire.fieldOrNull(map, 'country', wire.boolean),
      naturalFeature: wire.fieldOrNull(map, 'naturalFeature', wire.boolean),
      transitStation: wire.fieldOrNull(map, 'transitStation', wire.boolean),
      amenity: wire.fieldOrNull(map, 'amenity', wire.boolean),
      address: wire.fieldOrNull(map, 'address', wire.boolean),
      other: wire.fieldOrNull(map, 'other', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'populatedPlace': ?populatedPlace,
    'administrativeArea': ?administrativeArea,
    'country': ?country,
    'naturalFeature': ?naturalFeature,
    'transitStation': ?transitStation,
    'amenity': ?amenity,
    'address': ?address,
    'other': ?other,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PlaceCategoriesInput &&
          other.populatedPlace == populatedPlace &&
          other.administrativeArea == administrativeArea &&
          other.country == country &&
          other.naturalFeature == naturalFeature &&
          other.transitStation == transitStation &&
          other.amenity == amenity &&
          other.address == address &&
          other.other == this.other);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    populatedPlace,
    administrativeArea,
    country,
    naturalFeature,
    transitStation,
    amenity,
    address,
    other,
  ]);
}
