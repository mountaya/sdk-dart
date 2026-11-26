/// The width the cheapest connector of a matrix draws at, in pixels.
const double matrixLineMinWidth = 1;

/// The width the dearest connector of a matrix draws at, in pixels.
const double matrixLineMaxWidth = 6;

/// The width a connector costing [value] draws at in a matrix whose cheapest
/// connector costs [min] and dearest [max] (`geo.layers.matrix-width`): from
/// [matrixLineMinWidth] to [matrixLineMaxWidth],
/// `1 + (value - min) / (max - min) * 5`, held within the two.
///
/// A grid with no spread, `max` not above `min`, and a value or a bound that
/// is no finite number draw at the least, never at a width that is no number.
/// Finite numbers whose spread overflows a double answer the quotient IEEE 754
/// gives, as the contract's other SDKs answer it.
double matrixLineWidth(double value, double min, double max) {
  if (!value.isFinite || !min.isFinite || !max.isFinite || max <= min) {
    return matrixLineMinWidth;
  }
  final width =
      matrixLineMinWidth +
      (value - min) / (max - min) * (matrixLineMaxWidth - matrixLineMinWidth);
  if (width < matrixLineMinWidth) return matrixLineMinWidth;
  if (width > matrixLineMaxWidth) return matrixLineMaxWidth;
  return width;
}
