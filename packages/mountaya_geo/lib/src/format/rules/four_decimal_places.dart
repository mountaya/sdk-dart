import 'dart:typed_data';

/// The decimal places a position is written to.
const int _places = 4;

/// [magnitude], a finite number of zero or more, written with four decimal
/// places in Latin digits and a full stop.
///
/// Its binary value is rounded half away from zero, exactly, by integer
/// arithmetic rather than by a formatter, so a value exactly halfway between
/// two places, such as 0.03125, takes the larger. The digits come from no
/// formatter because a formatter's rounding and digits are its own to choose,
/// and a figure a reader sees has to read alike in every SDK. Every finite
/// magnitude is written in full, however large.
String fourDecimalPlaces(double magnitude) {
  final (significand, exponent) = _binaryParts(magnitude);
  // magnitude × 10^4 is significand × 10^4 × 2^exponent, exactly.
  final scaled = BigInt.from(significand) * BigInt.from(10000);
  final BigInt tenThousandths;
  if (exponent >= 0) {
    tenThousandths = scaled << exponent;
  } else {
    final shift = -exponent;
    final quotient = scaled >> shift;
    final remainder = scaled - (quotient << shift);
    tenThousandths = remainder >= (BigInt.one << (shift - 1))
        ? quotient + BigInt.one
        : quotient;
  }
  final digits = tenThousandths.toString().padLeft(_places + 1, '0');
  final point = digits.length - _places;
  return '${digits.substring(0, point)}.${digits.substring(point)}';
}

/// A finite [value] of zero or more as its whole significand and the power of
/// two it is scaled by.
(int, int) _binaryParts(double value) {
  final bytes = ByteData(8)..setFloat64(0, value);
  final bits = bytes.getUint64(0);
  final biased = (bits >> 52) & 0x7FF;
  final stored = bits & 0xFFFFFFFFFFFFF;
  if (biased == 0) return (stored, -1074);
  return (stored | (1 << 52), biased - 1075);
}
