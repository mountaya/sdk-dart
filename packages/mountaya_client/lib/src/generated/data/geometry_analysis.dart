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
import 'elevation_summary.dart';
import 'route_advisories.dart';
import 'slope_info.dart';
import 'speed_info.dart';
import 'surface_info.dart';
import 'trail_difficulty_info.dart';
import 'way_type_info.dart';

/// Surface, way type, and steepness analysis result for a geometry.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class GeometryAnalysis {
  /// Creates a `GeometryAnalysis` from the properties it is given.
  const GeometryAnalysis({
    this.elevation,
    this.elevations,
    this.slopeInfo,
    this.speedInfo,
    this.surfaceInfo,
    this.trailDifficultyInfo,
    this.wayTypeInfo,
    this.advisories,
  });

  /// Elevation summary over the analyzed geometry, including altitude bounds,
  /// total elevation gain/loss, and gradient extremes.
  final ElevationSummary? elevation;

  /// Elevation in meters above sea level, one value per vertex, in order: per
  /// input coordinate for `analyzeGeometry`, and per vertex of the returned
  /// route geometry for `directions` and `suggestions`. Lets the client build a
  /// 3D version of the line for an elevation profile. A vertex beyond 85.0511
  /// degrees of latitude, north or south, lies past the elevation source's
  /// coverage: it reads 0, which is no data rather than an altitude, and is
  /// left out of the ascent, descent, altitude, gradient and slope figures,
  /// which describe the covered part alone.
  final core.List<core.double>? elevations;

  /// Slope angle segments along the geometry in degrees, referencing coordinate
  /// indices.
  final core.List<SlopeInfo>? slopeInfo;

  /// Resolved travel speed segments along the geometry in km/h, referencing
  /// coordinate indices.
  ///
  /// This is the per-stretch speed the duration was integrated over, so summing
  /// each stretch's length divided by its value reproduces the duration
  /// exactly. The model slows a climb, speeds a descent, and charges for a
  /// coarse surface or a technical trail; an unanalysed stretch is charged for
  /// neither.
  final core.List<SpeedInfo>? speedInfo;

  /// Surface type segments along the geometry, referencing coordinate indices.
  /// `analyzeGeometry` covers a stretch it has no data for, or one the routing
  /// engine failed on (which `errors` then flags), with one UNKNOWN segment.
  /// Empty for the activities that carry no surface, way type or trail
  /// difficulty analysis: the four winter activities (BACKCOUNTRY_SKIING,
  /// SKI_TOURING, CROSS_COUNTRY_SKIING and SNOWSHOE_WALKING).
  final core.List<SurfaceInfo>? surfaceInfo;

  /// Trail difficulty segments along the geometry, referencing coordinate
  /// indices. Graded on the SAC hiking scale for walking activities and the
  /// mountain-biking scale for cycling ones. `analyzeGeometry` covers a stretch
  /// it has no data for, or one the routing engine failed on (which `errors`
  /// then flags), with one UNKNOWN segment. Empty for the activities with no
  /// analysis (see surfaceInfo), and on a route whose routing graph carries no
  /// trail-difficulty data.
  final core.List<TrailDifficultyInfo>? trailDifficultyInfo;

  /// Way type segments along the geometry, referencing coordinate indices.
  /// `analyzeGeometry` covers a stretch it has no data for, or one the routing
  /// engine failed on (which `errors` then flags), with one UNKNOWN segment.
  /// Empty for the activities with no analysis (see surfaceInfo).
  final core.List<WayTypeInfo>? wayTypeInfo;

  /// Route-level hazards the analyzed geometry crosses: tollways and
  /// access-restricted ways. For `analyzeGeometry` this is the union over the
  /// whole geometry, so a hazard anywhere along it raises the flag. Both flags
  /// are false and both lists empty for the activities with no analysis (see
  /// surfaceInfo) under `analyzeGeometry`, and when the activity cannot be
  /// routed at all.
  final RouteAdvisories? advisories;

  /// Reads a `GeometryAnalysis` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static GeometryAnalysis fromJson(core.Object? json) {
    final map = wire.object(json);
    return GeometryAnalysis(
      elevation: wire.fieldOrNull(map, 'elevation', ElevationSummary.fromJson),
      elevations: wire.fieldOrNull(map, 'elevations', wire.listOf(wire.number)),
      slopeInfo: wire.fieldOrNull(
        map,
        'slopeInfo',
        wire.listOf(SlopeInfo.fromJson),
      ),
      speedInfo: wire.fieldOrNull(
        map,
        'speedInfo',
        wire.listOf(SpeedInfo.fromJson),
      ),
      surfaceInfo: wire.fieldOrNull(
        map,
        'surfaceInfo',
        wire.listOf(SurfaceInfo.fromJson),
      ),
      trailDifficultyInfo: wire.fieldOrNull(
        map,
        'trailDifficultyInfo',
        wire.listOf(TrailDifficultyInfo.fromJson),
      ),
      wayTypeInfo: wire.fieldOrNull(
        map,
        'wayTypeInfo',
        wire.listOf(WayTypeInfo.fromJson),
      ),
      advisories: wire.fieldOrNull(map, 'advisories', RouteAdvisories.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'elevation': ?elevation?.toJson(),
    'elevations': ?elevations,
    'slopeInfo': ?wire.orNull(
      slopeInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'speedInfo': ?wire.orNull(
      speedInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'surfaceInfo': ?wire.orNull(
      surfaceInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'trailDifficultyInfo': ?wire.orNull(
      trailDifficultyInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'wayTypeInfo': ?wire.orNull(
      wayTypeInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'advisories': ?advisories?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GeometryAnalysis &&
          other.elevation == elevation &&
          wire.same(other.elevations, elevations) &&
          wire.same(other.slopeInfo, slopeInfo) &&
          wire.same(other.speedInfo, speedInfo) &&
          wire.same(other.surfaceInfo, surfaceInfo) &&
          wire.same(other.trailDifficultyInfo, trailDifficultyInfo) &&
          wire.same(other.wayTypeInfo, wayTypeInfo) &&
          other.advisories == advisories);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    elevation,
    wire.hashOf(elevations),
    wire.hashOf(slopeInfo),
    wire.hashOf(speedInfo),
    wire.hashOf(surfaceInfo),
    wire.hashOf(trailDifficultyInfo),
    wire.hashOf(wayTypeInfo),
    advisories,
  ]);
}
