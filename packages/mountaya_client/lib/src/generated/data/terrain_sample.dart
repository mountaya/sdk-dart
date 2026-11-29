// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'aspect_octant.dart';
import 'steepness_band.dart';

/// A single surface reading. Shared by all three terrain queries.
///
/// A reading is reported as outside DEM coverage, with a null elevation, slope
/// and aspect, both when the point lies beyond the DEM and when the DEM tile
/// holding it could not be fetched. A query fails with INTERNAL_ERROR only when
/// no tile at all could be fetched.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class TerrainSample {
  /// Creates a `TerrainSample` from the properties it is given.
  const TerrainSample({
    this.point,
    this.elevation,
    this.slope,
    this.aspect,
    this.aspectOctant,
    this.steepnessBand,
    this.distanceMeters,
  });

  /// Echo of the sampled [longitude, latitude] point (WGS 84).
  final core.List<core.double>? point;

  /// Elevation in meters above sea level; null when the point falls outside DEM
  /// coverage.
  final core.double? elevation;

  /// Slope angle in degrees; null when the point falls outside DEM coverage.
  final core.double? slope;

  /// Downhill aspect as a compass bearing in degrees (0-360, 0 = north); null
  /// when the point falls outside DEM coverage or the surface is flat.
  final core.double? aspect;

  /// Compass octant of the downhill aspect; null whenever aspect is null.
  final AspectOctant? aspectOctant;

  /// Steepness band derived from the slope, matching the steepness overlay's
  /// legend; null below 25 degrees or outside DEM coverage.
  final SteepnessBand? steepnessBand;

  /// Distance along the geometry from its start, in meters; null outside a
  /// terrainProfile result.
  ///
  /// It is carried per sample rather than implied by the index because
  /// `spacingMeters` is a target, not a constant: every input vertex is
  /// retained, so a sample immediately after a bend sits closer than the
  /// interval, and a very long line is sampled more coarsely. Multiplying the
  /// index by the spacing would place every sample after the first bend in the
  /// wrong place.
  final core.double? distanceMeters;

  /// Reads a `TerrainSample` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainSample fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainSample(
      point: wire.fieldOrNull(map, 'point', wire.listOf(wire.number)),
      elevation: wire.fieldOrNull(map, 'elevation', wire.number),
      slope: wire.fieldOrNull(map, 'slope', wire.number),
      aspect: wire.fieldOrNull(map, 'aspect', wire.number),
      aspectOctant: wire.fieldOrNull(
        map,
        'aspectOctant',
        AspectOctant.fromJson,
      ),
      steepnessBand: wire.fieldOrNull(
        map,
        'steepnessBand',
        SteepnessBand.fromJson,
      ),
      distanceMeters: wire.fieldOrNull(map, 'distanceMeters', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'point': ?point,
    'elevation': ?elevation,
    'slope': ?slope,
    'aspect': ?aspect,
    'aspectOctant': ?aspectOctant,
    'steepnessBand': ?steepnessBand,
    'distanceMeters': ?distanceMeters,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainSample &&
          wire.same(other.point, point) &&
          other.elevation == elevation &&
          other.slope == slope &&
          other.aspect == aspect &&
          other.aspectOctant == aspectOctant &&
          other.steepnessBand == steepnessBand &&
          other.distanceMeters == distanceMeters);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(point),
    elevation,
    slope,
    aspect,
    aspectOctant,
    steepnessBand,
    distanceMeters,
  ]);
}
