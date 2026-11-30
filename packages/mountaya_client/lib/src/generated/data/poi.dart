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
import 'osm_ref.dart';
import 'osm_tag.dart';
import 'poi_category.dart';

/// A single point-of-interest result.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class POI {
  /// Creates a `POI` from the properties it is given.
  const POI({
    this.osm,
    this.name,
    this.category,
    this.point,
    this.elevation,
    this.tags,
    this.distanceMeters,
    this.country,
    this.countryName,
    this.region,
    this.city,
  });

  /// Reference to the underlying OpenStreetMap feature.
  final OSMRef? osm;

  /// Localized display name.
  final core.String? name;

  /// Canonical POI category mapped from the underlying OSM tags.
  final POICategory? category;

  /// Centroid as [longitude, latitude].
  final core.List<core.double>? point;

  /// Elevation in meters above sea level, read from the OSM "ele" tag. Often
  /// null: present only where the place data carries that tag.
  final core.double? elevation;

  /// Selected OSM tags useful for UI rendering, present only where the place
  /// data carries them. Not exhaustive, and often empty.
  final core.List<OSMTag>? tags;

  /// Distance in meters from the buffered geometry itself, measured to its
  /// nearest edge rather than its nearest vertex, and 0 for a POI inside a
  /// Polygon (outside its holes). Only set when the query used a buffered area.
  final core.double? distanceMeters;

  /// ISO 3166-1 alpha-2 country code, e.g. "FR" or "BE". Null when the upstream
  /// geocoder did not resolve admin context.
  final core.String? country;

  /// Localized display name of the POI's country. Null when not available.
  final core.String? countryName;

  /// Administrative region or state the POI belongs to (e.g. Haute-Savoie).
  /// Null when not available.
  final core.String? region;

  /// City the POI belongs to. Null when not available.
  final core.String? city;

  /// Reads a `POI` from the JSON object the contract describes, ignoring every
  /// key it does not declare.
  static POI fromJson(core.Object? json) {
    final map = wire.object(json);
    return POI(
      osm: wire.fieldOrNull(map, 'osm', OSMRef.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      category: wire.fieldOrNull(map, 'category', POICategory.fromJson),
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      elevation: wire.fieldOrNull(map, 'elevation', wire.number),
      tags: wire.fieldOrNull(map, 'tags', wire.listOf(OSMTag.fromJson)),
      distanceMeters: wire.fieldOrNull(map, 'distanceMeters', wire.number),
      country: wire.fieldOrNull(map, 'country', wire.string),
      countryName: wire.fieldOrNull(map, 'countryName', wire.string),
      region: wire.fieldOrNull(map, 'region', wire.string),
      city: wire.fieldOrNull(map, 'city', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'osm': ?osm?.toJson(),
    'name': ?name,
    'category': ?category,
    'point': ?point,
    'elevation': ?elevation,
    'tags': ?wire.orNull(tags, (v0) => [for (final e0 in v0) e0.toJson()]),
    'distanceMeters': ?distanceMeters,
    'country': ?country,
    'countryName': ?countryName,
    'region': ?region,
    'city': ?city,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is POI &&
          other.osm == osm &&
          other.name == name &&
          other.category == category &&
          wire.same(other.point, point) &&
          other.elevation == elevation &&
          wire.same(other.tags, tags) &&
          other.distanceMeters == distanceMeters &&
          other.country == country &&
          other.countryName == countryName &&
          other.region == region &&
          other.city == city);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    osm,
    name,
    category,
    wire.hashOf(point),
    elevation,
    wire.hashOf(tags),
    distanceMeters,
    country,
    countryName,
    region,
    city,
  ]);
}
