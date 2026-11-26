import 'dart:math' as math;

/// The foot of a point on a segment in a plane: where it stands on the
/// segment, as a fraction of it from its start in [0, 1], and its distance
/// from the point.
///
/// The point is ([pointX], [pointY]) and the segment runs from ([startX],
/// [startY]) to ([endX], [endY]). The foot is the projection onto the line
/// through the segment, clamped onto the segment, so a point past an end has
/// its foot on that end, and a segment that is one point has its foot there.
/// It is the one statement of the projection a corridor measures and a
/// traveller's progress along a route stands on, so the two read one foot:
/// [planarFootFraction] and [planarFootDistance] answer its two figures one
/// number at a time, for a walk over a long line that allocates nothing per
/// segment.
({double fraction, double distance}) planarFoot(
  double pointX,
  double pointY,
  double startX,
  double startY,
  double endX,
  double endY,
) {
  final fraction = planarFootFraction(
    pointX,
    pointY,
    startX,
    startY,
    endX,
    endY,
  );
  return (
    fraction: fraction,
    distance: planarFootDistance(
      pointX,
      pointY,
      startX,
      startY,
      endX,
      endY,
      fraction,
    ),
  );
}

/// Where the foot of the point ([pointX], [pointY]) stands on the segment from
/// ([startX], [startY]) to ([endX], [endY]), as a fraction of it from its
/// start in [0, 1]: the `fraction` [planarFoot] answers.
double planarFootFraction(
  double pointX,
  double pointY,
  double startX,
  double startY,
  double endX,
  double endY,
) {
  final spanX = endX - startX;
  final spanY = endY - startY;
  final lengthSquared = spanX * spanX + spanY * spanY;
  return lengthSquared == 0
      ? 0.0
      : _heldWithinUnit(
          ((pointX - startX) * spanX + (pointY - startY) * spanY) /
              lengthSquared,
        );
}

/// The distance from the point ([pointX], [pointY]) to the foot that stands
/// at [fraction] of the segment from ([startX], [startY]) to ([endX],
/// [endY]): the `distance` [planarFoot] answers, for the fraction
/// [planarFootFraction] answers.
double planarFootDistance(
  double pointX,
  double pointY,
  double startX,
  double startY,
  double endX,
  double endY,
  double fraction,
) {
  final dx = pointX - (startX + fraction * (endX - startX));
  final dy = pointY - (startY + fraction * (endY - startY));
  return math.sqrt(dx * dx + dy * dy);
}

/// [value] held within [0, 1], `NaN` staying `NaN`.
double _heldWithinUnit(double value) {
  if (value < 0) return 0;
  if (value > 1) return 1;
  return value;
}
