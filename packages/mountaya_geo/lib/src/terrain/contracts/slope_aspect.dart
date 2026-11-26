import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// How steep the ground is at a point, and which way it falls
/// (`geo.terrain.slope-aspect`).
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares, and no aspect is
/// another value than any bearing.
@immutable
final class SlopeAspect {
  /// A slope of [slope] degrees falling towards [aspect].
  const SlopeAspect({required this.slope, required this.aspect});

  /// The angle of the ground from the horizontal, in degrees: 0 on flat
  /// ground.
  final double slope;

  /// The compass bearing the ground falls towards, in degrees within
  /// [0, 360), 0 north and 90 east, or `null` on flat ground, which faces
  /// nowhere.
  ///
  /// A bearing of 0 is a north-facing slope.
  final double? aspect;

  @override
  bool operator ==(Object other) =>
      other is SlopeAspect &&
      geoEquals(other.slope, slope) &&
      geoEquals(other.aspect, aspect);

  @override
  int get hashCode => Object.hash(geoHash(slope), geoHash(aspect));

  @override
  String toString() => 'SlopeAspect(slope: $slope, aspect: $aspect)';
}
