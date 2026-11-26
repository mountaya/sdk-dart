import 'dart:math' as math;

import '../contracts/slope_unit.dart';
import 'convert_angle.dart';
import 'convert_proportion.dart';

/// [value] converted between degrees, a percentage grade and a rise-over-run
/// ratio through the tangent (`geo.units.slope`).
///
/// A grade is the ratio in hundredths and an angle its arctangent, so
/// forty-five degrees is a hundred percent, not forty-five. A descent keeps its
/// sign, a value in its own unit is returned as it is, and nothing is clamped.
double convertSlope(double value, SlopeUnit from, SlopeUnit to) {
  if (from == to) return value;
  final ratio = switch (from) {
    SlopeUnit.degrees => math.tan(value * radiansPerDegree),
    SlopeUnit.percentage => value / percentPerRatio,
    SlopeUnit.ratio => value,
  };
  return switch (to) {
    SlopeUnit.degrees => math.atan(ratio) * degreesPerRadian,
    SlopeUnit.percentage => ratio * percentPerRatio,
    SlopeUnit.ratio => ratio,
  };
}
