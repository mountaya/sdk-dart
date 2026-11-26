import 'dart:math' as math;

import 'package:flutter/painting.dart' show Offset, Rect, Size;

import 'clear_of_frame.dart';

/// Where the top-left corner of the label of a tapped marker, of [label],
/// stands, its marker's point at [point], in the map's logical pixels.
///
/// The label stands [offset] past the point toward the end its text runs to,
/// to its right in a left-to-right layout and to its left where
/// [isRightToLeft], centred on the point's height. It keeps to [bounds], the
/// map's safe area, moved back inside where it would pass an edge. A label
/// that would then lay over [keepClear], the watermark's frame while the map
/// keeps it clear, is moved clear of it by the smallest move, below the frame
/// or to its right, as the readout's card is ([clearOfFrame]), and where
/// nothing inside the safe area clears it, it stands with its top at the
/// frame's bottom: the label is drawn above the mark and never over it.
Offset markerLabelOrigin({
  required Offset point,
  required Size label,
  required double offset,
  required bool isRightToLeft,
  required Rect bounds,
  Rect? keepClear,
}) {
  final left = isRightToLeft
      ? point.dx - offset - label.width
      : point.dx + offset;
  final top = point.dy - label.height / 2;
  final placed = Offset(
    left.clamp(bounds.left, math.max(bounds.left, bounds.right - label.width)),
    top.clamp(bounds.top, math.max(bounds.top, bounds.bottom - label.height)),
  );
  if (keepClear == null) return placed;
  return clearOfFrame(placed, size: label, frame: keepClear, bounds: bounds);
}
