/// [value] held within [low] and [high]: [low] where it lies below, [high]
/// where it lies above, and itself otherwise.
///
/// Unlike `num.clamp`, which orders `NaN` above every number, a value that is
/// `NaN` stays `NaN`, so an unknown number stays unknown.
double heldWithin(double value, double low, double high) {
  if (value < low) return low;
  if (value > high) return high;
  return value;
}
