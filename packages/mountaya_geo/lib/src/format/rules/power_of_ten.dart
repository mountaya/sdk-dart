/// The powers of ten a double holds exactly, 10^0 to 10^22.
final List<double> _exactPowersOfTen = () {
  final powers = <double>[];
  var power = 1.0;
  for (var index = 0; index < 23; index++) {
    powers.add(power);
    power *= 10.0;
  }
  return List<double>.unmodifiable(powers);
}();

/// 10 to the power [exponent], from 0 up: exact to 10^22, which is every power
/// a double holds exactly, and a product of exact powers past it.
double powerOfTen(int exponent) {
  final last = _exactPowersOfTen.length - 1;
  var remaining = exponent < 0 ? 0 : exponent;
  var power = 1.0;
  while (remaining > last) {
    power *= _exactPowersOfTen[last];
    remaining -= last;
  }
  return power * _exactPowersOfTen[remaining];
}
