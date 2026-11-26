import '../contracts/proportion_unit.dart';
import 'scale_by_ratio.dart';

/// The percent in a ratio of one, the `percentPerRatio` the units fixtures
/// declare.
const int percentPerRatio = 100;

/// [value] converted between a ratio and a percentage, a ratio of one being a
/// hundred percent (`geo.units.convert`).
///
/// Nothing is clamped: a ratio of 2.5 is 250 percent.
double convertProportion(
  double value,
  ProportionUnit from,
  ProportionUnit to,
) => scaleByRatio(value, _percent(from), _percent(to));

int _percent(ProportionUnit unit) => switch (unit) {
  ProportionUnit.percent => 1,
  ProportionUnit.ratio => percentPerRatio,
};
