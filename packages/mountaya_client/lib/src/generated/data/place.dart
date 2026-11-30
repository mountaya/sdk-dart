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
import 'osm_ref.dart';
import 'place_category.dart';

/// A single geocoded place result. Coordinates are GeoJSON-shaped arrays
/// (longitude before latitude).
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class Place {
  /// Creates a `Place` from the properties it is given.
  const Place({
    this.osm,
    this.name,
    this.label,
    this.layer,
    this.category,
    this.point,
    this.bounds,
    this.country,
    this.countryName,
    this.region,
    this.county,
    this.city,
    this.postcode,
    this.street,
    this.houseNumber,
  });

  /// Reference to the underlying OpenStreetMap feature.
  final OSMRef? osm;

  /// Localized display name.
  final core.String? name;

  /// Single-line label built from the house number and street, the city (or the
  /// district when there is no city), the region and the country, in that
  /// order, leaving out any the place does not carry.
  final core.String? label;

  /// Canonical geocoding layer for this place.
  final GeocodeLayer? layer;

  /// Canonical category for this place. Drives category-specific UI and is the
  /// dimension along which PlaceCategoriesInput filters geocoding output.
  final PlaceCategory? category;

  /// Centroid as [longitude, latitude].
  final core.List<core.double>? point;

  /// Optional extent as [minLongitude, minLatitude, maxLongitude, maxLatitude].
  /// Null when no bounds are known.
  final core.List<core.double>? bounds;

  /// ISO 3166-1 alpha-2 country code. Example: "FR". Null when the upstream
  /// geocoder did not resolve administrative context for this result.
  final core.String? country;

  /// Localized country display name. Null when the upstream geocoder did not
  /// resolve administrative context for this result.
  final core.String? countryName;

  /// Administrative region or state. Null when the upstream geocoder did not
  /// resolve administrative context for this result.
  final core.String? region;

  /// Administrative county or department. Null when the upstream geocoder did
  /// not resolve administrative context for this result.
  final core.String? county;

  /// City name. Null when the upstream geocoder did not resolve administrative
  /// context for this result.
  final core.String? city;

  /// Postal code. Null when the result is coarser than a postcode, or the
  /// upstream geocoder did not resolve one.
  final core.String? postcode;

  /// Street name. Null unless the result resolved to a street or an address on
  /// one.
  final core.String? street;

  /// Building number on the street. Null unless the result resolved to a
  /// specific address.
  final core.String? houseNumber;

  /// Reads a `Place` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Place fromJson(core.Object? json) {
    final map = wire.object(json);
    return Place(
      osm: wire.fieldOrNull(map, 'osm', OSMRef.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      label: wire.fieldOrNull(map, 'label', wire.string),
      layer: wire.fieldOrNull(map, 'layer', GeocodeLayer.fromJson),
      category: wire.fieldOrNull(map, 'category', PlaceCategory.fromJson),
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      bounds: wire.fieldOrNull(map, 'bounds', wire.listOf(wire.number)),
      country: wire.fieldOrNull(map, 'country', wire.string),
      countryName: wire.fieldOrNull(map, 'countryName', wire.string),
      region: wire.fieldOrNull(map, 'region', wire.string),
      county: wire.fieldOrNull(map, 'county', wire.string),
      city: wire.fieldOrNull(map, 'city', wire.string),
      postcode: wire.fieldOrNull(map, 'postcode', wire.string),
      street: wire.fieldOrNull(map, 'street', wire.string),
      houseNumber: wire.fieldOrNull(map, 'houseNumber', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'osm': ?osm?.toJson(),
    'name': ?name,
    'label': ?label,
    'layer': ?layer,
    'category': ?category,
    'point': ?point,
    'bounds': ?bounds,
    'country': ?country,
    'countryName': ?countryName,
    'region': ?region,
    'county': ?county,
    'city': ?city,
    'postcode': ?postcode,
    'street': ?street,
    'houseNumber': ?houseNumber,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Place &&
          other.osm == osm &&
          other.name == name &&
          other.label == label &&
          other.layer == layer &&
          other.category == category &&
          wire.same(other.point, point) &&
          wire.same(other.bounds, bounds) &&
          other.country == country &&
          other.countryName == countryName &&
          other.region == region &&
          other.county == county &&
          other.city == city &&
          other.postcode == postcode &&
          other.street == street &&
          other.houseNumber == houseNumber);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    osm,
    name,
    label,
    layer,
    category,
    wire.hashOf(point),
    wire.hashOf(bounds),
    country,
    countryName,
    region,
    county,
    city,
    postcode,
    street,
    houseNumber,
  ]);
}
