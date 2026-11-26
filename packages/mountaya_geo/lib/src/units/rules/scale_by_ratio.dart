/// [value] times [numerator] over [denominator], two whole magnitudes in one
/// quantity's base unit, the pair reduced by its greatest common divisor first.
///
/// A factor that reduces to a whole number multiplies once and one that
/// reduces to a whole fraction divides once, so a mile is 5,280 feet exactly
/// rather than a product of two rounded factors.
double scaleByRatio(double value, int numerator, int denominator) {
  final divisor = numerator.gcd(denominator);
  final up = numerator ~/ divisor;
  final down = denominator ~/ divisor;
  if (down == 1) return value * up;
  if (up == 1) return value / down;
  return value * up / down;
}
