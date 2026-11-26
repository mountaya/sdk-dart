import 'dart:math' as math;

import 'package:flutter/painting.dart' show Offset, Rect, Size;

import 'clear_of_frame.dart';

/// Where the top-left corner of a readout's card of [card] stands, pressed at
/// [point], in the map's logical pixels (`map.readout.open`).
///
/// The card stands with its top-left corner at the point, flipped to the left
/// of the point where it would pass [bounds]' right edge and above it where it
/// would pass its bottom one, [bounds] being the map's safe area, and moved
/// back inside a safe area too small for either. A card that would then lay
/// over [keepClear], the watermark's frame while the map keeps it clear, is
/// moved clear of it by the smallest move ([clearOfFrame]), and where nothing
/// inside the safe area clears it, the card opens with its top at the frame's
/// bottom and the map's edge cuts it.
Offset readoutOrigin({
  required Offset point,
  required Size card,
  required Rect bounds,
  Rect? keepClear,
}) {
  final right = point.dx + card.width > bounds.right
      ? point.dx - card.width
      : point.dx;
  final down = point.dy + card.height > bounds.bottom
      ? point.dy - card.height
      : point.dy;
  final placed = Offset(
    right.clamp(bounds.left, math.max(bounds.left, bounds.right - card.width)),
    down.clamp(bounds.top, math.max(bounds.top, bounds.bottom - card.height)),
  );
  if (keepClear == null) return placed;
  return clearOfFrame(placed, size: card, frame: keepClear, bounds: bounds);
}
