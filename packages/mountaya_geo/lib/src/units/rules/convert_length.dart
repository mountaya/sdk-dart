import '../contracts/length_unit.dart';
import 'scale_by_ratio.dart';

/// The international inch, in tenths of a millimeter.
const int _inch = 254;

/// The meter, in tenths of a millimeter.
const int _meter = 10000;

/// [value] converted from one length unit to another through the exact values
/// that define them (`geo.units.convert`): an inch is 2.54 cm, a foot twelve
/// inches and a mile 5,280 feet.
///
/// Nothing is clamped, and a value that is not finite converts to itself.
double convertLength(double value, LengthUnit from, LengthUnit to) =>
    scaleByRatio(value, tenthsOfMillimeter(from), tenthsOfMillimeter(to));

/// The length of [unit] in tenths of a millimeter, the largest unit in which
/// every defining value is whole.
int tenthsOfMillimeter(LengthUnit unit) => switch (unit) {
  LengthUnit.centimeter => 100,
  LengthUnit.foot => 12 * _inch,
  LengthUnit.inch => _inch,
  LengthUnit.kilometer => 1000 * _meter,
  LengthUnit.meter => _meter,
  LengthUnit.mile => 5280 * 12 * _inch,
};
