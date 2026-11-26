import 'power_of_ten.dart';

/// The most fraction digits a number is rounded to; a request for more reads
/// this many.
const int maxFractionDigits = 20;

/// The magnitude, scaled to the digits kept, from which the rounding leaves a
/// value as it is: 2^48.
///
/// Under it a double's neighbours are so close that only one decimal of one
/// more digit than kept reads as it, so the halfway decimal is that one or
/// none.
const double _scaledLimit = 281474976710656;

/// [value] rounded to [fractionDigits] places, half away from zero on its
/// decimal value: the decimal a reader would write the double as, never the
/// binary value it holds.
///
/// 0.85 is held as 0.849999..., and to one place it is 0.9, as it reads; 2.675
/// to two places is 2.68. Each number a reader is shown is rounded here, before
/// `package:intl` sees it, so the figure is the same in every SDK. The answer
/// is the double nearest the rounded decimal. A value that rounds to zero is
/// +0, so it is printed with no sign. A value that is not finite comes back as
/// it is, and so does one so large that no place it is rounded to is a
/// fraction of it. [fractionDigits] is read within 0 and [maxFractionDigits].
double roundHalfAwayFromZero(double value, int fractionDigits) {
  if (!value.isFinite) return value;
  final scale = powerOfTen(fractionDigits.clamp(0, maxFractionDigits));
  final magnitude = value.abs();
  final scaled = magnitude * scale;
  if (scaled >= _scaledLimit) return value;
  final lower = scaled.floorToDouble();
  // The halfway decimal above `lower`, as the double nearest it: an odd count
  // of halves over a power of ten, each exact, divided once.
  final halfway = (2.0 * lower + 1.0) / (2.0 * scale);
  final count = magnitude >= halfway ? lower + 1.0 : lower;
  if (count == 0.0) return 0;
  final rounded = count / scale;
  return value < 0.0 ? -rounded : rounded;
}
