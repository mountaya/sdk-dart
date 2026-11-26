/// [value] rounded to the nearest whole number, a half up.
///
/// The fraction is read exactly, so 0.49999999999999994 rounds down where
/// adding a half first would not.
double roundHalfUp(double value) {
  final whole = value.floorToDouble();
  return value - whole >= 0.5 ? whole + 1 : whole;
}
