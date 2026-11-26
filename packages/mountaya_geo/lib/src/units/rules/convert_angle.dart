import 'dart:math' as math;

import '../contracts/angle_unit.dart';

/// The radians in a degree, pi over 180.
const double radiansPerDegree = math.pi / 180;

/// The degrees in a radian, 180 over pi, the `degreesPerRadian`
/// `geo/units-convert.json` declares.
const double degreesPerRadian = 180 / math.pi;

/// [value] converted from one angle unit to the other through pi over 180
/// (`geo.units.convert`).
///
/// A value in its own unit is returned as it is, and nothing is reduced to one
/// turn.
double convertAngle(double value, AngleUnit from, AngleUnit to) {
  if (from == to) return value;
  if (to == AngleUnit.radian) return value * radiansPerDegree;
  return value * degreesPerRadian;
}
