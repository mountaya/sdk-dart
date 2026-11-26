import 'dart:math' as math;

import 'package:flutter/painting.dart' show Offset, Rect, Size;

/// Where a box of [size], placed at [origin], stands once clear of [frame],
/// the watermark's, inside [bounds], the safe area it keeps to.
///
/// A box that lays over no part of the frame stays where it is. One that does
/// is moved by the smallest move that clears it and keeps it inside [bounds]:
/// below the frame or to its right, the frame standing in the safe area's
/// top-left corner. Where neither keeps it inside [bounds], it stands with its
/// top at the frame's bottom, where the map's edge cuts it: the mark is never
/// covered.
Offset clearOfFrame(
  Offset origin, {
  required Size size,
  required Rect frame,
  required Rect bounds,
}) {
  if (!(origin & size).overlaps(frame)) return origin;
  final below = Offset(origin.dx, math.max(origin.dy, frame.bottom));
  final beside = Offset(math.max(origin.dx, frame.right), origin.dy);
  final fitsBelow = below.dy + size.height <= bounds.bottom;
  final fitsBeside = beside.dx + size.width <= bounds.right;
  if (fitsBelow && fitsBeside) {
    return (below - origin).distance <= (beside - origin).distance
        ? below
        : beside;
  }
  if (fitsBeside) return beside;
  return below;
}
