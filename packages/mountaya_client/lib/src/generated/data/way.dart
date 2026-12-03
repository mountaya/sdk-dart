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
import 'osm_ref.dart';

/// A single named way result.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class Way {
  /// Creates a `Way` from the properties it is given.
  const Way({
    this.osm,
    this.name,
    this.highway,
    this.surface,
    this.sacScale,
    this.point,
    this.bounds,
    this.coordinates,
    this.activityCompatible,
    this.country,
    this.countryName,
    this.region,
    this.city,
  });

  /// Reference to the underlying OpenStreetMap feature.
  final OSMRef? osm;

  /// Localized display name.
  final core.String? name;

  /// OSM highway tag value (e.g. path, track, footway).
  final core.String? highway;

  /// OSM surface tag value. Often null: present only where the way's data
  /// carries that tag.
  final core.String? surface;

  /// OSM sac_scale tag value. Often null: present only where the way's data
  /// carries that tag.
  final core.String? sacScale;

  /// Representative coordinate as [longitude, latitude].
  final core.List<core.double>? point;

  /// Bounding box as [minLongitude, minLatitude, maxLongitude, maxLatitude].
  /// Null when the upstream geocoder returned no extent.
  final core.List<core.double>? bounds;

  /// Polyline coordinates as a list of [longitude, latitude] pairs; null when
  /// the upstream geocoder did not provide a polyline.
  final core.List<core.List<core.double>>? coordinates;

  /// Activities whose routing profile accepts this way.
  ///
  /// Reports what was actually established, not the full catalog. Filtering the
  /// search to one activity narrows this to that activity alone: the other
  /// compatible ones are neither checked nor claimed, because a filtered search
  /// verifies only what it was asked about. Read an absent activity as
  /// unreported rather than as refused.
  final core.List<ActivitySlug>? activityCompatible;

  /// ISO 3166-1 alpha-2 country code, e.g. "FR" or "BE". Null when the upstream
  /// geocoder did not resolve admin context.
  final core.String? country;

  /// Localized display name of the way's country. Null when not available.
  final core.String? countryName;

  /// Administrative region or state the way belongs to (e.g. Haute-Savoie).
  /// Null when not available.
  final core.String? region;

  /// City the way belongs to. Null when not available.
  final core.String? city;

  /// Reads a `Way` from the JSON object the contract describes, ignoring every
  /// key it does not declare.
  static Way fromJson(core.Object? json) {
    final map = wire.object(json);
    return Way(
      osm: wire.fieldOrNull(map, 'osm', OSMRef.fromJson),
      name: wire.fieldOrNull(map, 'name', wire.string),
      highway: wire.fieldOrNull(map, 'highway', wire.string),
      surface: wire.fieldOrNull(map, 'surface', wire.string),
      sacScale: wire.fieldOrNull(map, 'sacScale', wire.string),
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      bounds: wire.fieldOrNull(map, 'bounds', wire.listOf(wire.number)),
      coordinates: wire.fieldOrNull(
        map,
        'coordinates',
        wire.listOf(wire.listOf(wire.number)),
      ),
      activityCompatible: wire.fieldOrNull(
        map,
        'activityCompatible',
        wire.listOf(ActivitySlug.fromJson),
      ),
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
    'highway': ?highway,
    'surface': ?surface,
    'sacScale': ?sacScale,
    'point': ?point,
    'bounds': ?bounds,
    'coordinates': ?coordinates,
    'activityCompatible': ?activityCompatible,
    'country': ?country,
    'countryName': ?countryName,
    'region': ?region,
    'city': ?city,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Way &&
          other.osm == osm &&
          other.name == name &&
          other.highway == highway &&
          other.surface == surface &&
          other.sacScale == sacScale &&
          wire.same(other.point, point) &&
          wire.same(other.bounds, bounds) &&
          wire.same(other.coordinates, coordinates) &&
          wire.same(other.activityCompatible, activityCompatible) &&
          other.country == country &&
          other.countryName == countryName &&
          other.region == region &&
          other.city == city);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    osm,
    name,
    highway,
    surface,
    sacScale,
    wire.hashOf(point),
    wire.hashOf(bounds),
    wire.hashOf(coordinates),
    wire.hashOf(activityCompatible),
    country,
    countryName,
    region,
    city,
  ]);
}
