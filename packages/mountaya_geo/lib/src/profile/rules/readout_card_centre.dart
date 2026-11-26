import 'dart:math' as math;

/// How far beside the cursor a profile's readout card stands, from the
/// cursor to the card's centre, in the chart's unit.
const double _cardOffset = 70;

/// How far inside the chart's edges the card's centre stays, in the chart's
/// unit.
const double _cardMargin = 60;

/// Where the centre of a profile's readout card stands across a chart [width]
/// wide, for a cursor standing at [cursorX]: beside the cursor, on its right
/// in the chart's left half and on its left in the right half, so the card
/// never covers the curve the cursor reads, and held inside the chart's
/// edges.
double readoutCardCentre(double cursorX, double width) {
  final side = cursorX > width / 2 ? -_cardOffset : _cardOffset;
  return (cursorX + side)
      .clamp(_cardMargin, math.max(_cardMargin, width - _cardMargin))
      .toDouble();
}
