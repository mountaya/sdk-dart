/// [numerator] over [denominator], reduced as `scaleByRatio` reduces it,
/// divided by [value]: a rate read as a pace, or a pace as a rate.
///
/// A value of zero answers an infinity.
double invertByRatio(double value, int numerator, int denominator) {
  final divisor = numerator.gcd(denominator);
  final up = numerator ~/ divisor;
  final down = denominator ~/ divisor;
  return down == 1 ? up / value : up / (value * down);
}
