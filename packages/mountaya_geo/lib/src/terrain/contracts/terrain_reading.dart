import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// The terrain at a point (`geo.terrain.elevation-sample`): its [elevation]
/// in meters, its [slope] in degrees and its [aspect], the bearing it falls
/// towards.
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares.
@immutable
final class TerrainReading {
  /// The terrain at [elevation] meters, sloping [slope] degrees towards
  /// [aspect].
  const TerrainReading({required this.elevation, this.slope, this.aspect});

  /// The height of the ground, in meters.
  final double elevation;

  /// The angle of the ground from the horizontal, in degrees, or `null` where
  /// the reading states none.
  final double? slope;

  /// The compass bearing the ground falls towards, in degrees within
  /// [0, 360), 0 north and 90 east, or `null` on flat ground, which faces
  /// nowhere, and where the reading states none.
  final double? aspect;

  @override
  bool operator ==(Object other) =>
      other is TerrainReading &&
      geoEquals(other.elevation, elevation) &&
      geoEquals(other.slope, slope) &&
      geoEquals(other.aspect, aspect);

  @override
  int get hashCode =>
      Object.hash(geoHash(elevation), geoHash(slope), geoHash(aspect));

  @override
  String toString() =>
      'TerrainReading(elevation: $elevation, slope: $slope, aspect: $aspect)';
}
