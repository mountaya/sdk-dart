import 'package:flutter/painting.dart' show Offset, Rect, Size;

import '../contracts/map_corner.dart';
import 'clear_of_frame.dart';

/// Where the top-left corner of a control stack of [stack] stands in
/// [corner] of a map whose safe area is [safeArea], in the map's logical
/// pixels: [inset] inside the safe area's edges at that corner.
///
/// A stack that would then lay over [keepClear], the watermark's frame while
/// the map keeps it clear, is moved clear of it as far from it as from the
/// safe area's edges, [inset], by the smallest move that keeps it inside the
/// safe area ([clearOfFrame]), in whichever corner it sits: a stack in the
/// top-left corner starts below the frame, and one in the top-right corner of
/// a map too narrow for both stands below it too.
Offset controlStackOrigin({
  required MapCorner corner,
  required Size stack,
  required Rect safeArea,
  required double inset,
  Rect? keepClear,
}) {
  final room = safeArea.deflate(inset);
  final left = switch (corner) {
    MapCorner.topLeft || MapCorner.bottomLeft => room.left,
    MapCorner.topRight || MapCorner.bottomRight => room.right - stack.width,
  };
  final top = switch (corner) {
    MapCorner.topLeft || MapCorner.topRight => room.top,
    MapCorner.bottomLeft || MapCorner.bottomRight => room.bottom - stack.height,
  };
  final origin = Offset(left, top);
  if (keepClear == null) return origin;
  return clearOfFrame(
    origin,
    size: stack,
    frame: keepClear.inflate(inset),
    bounds: room,
  );
}
