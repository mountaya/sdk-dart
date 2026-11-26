import 'package:flutter/painting.dart' show Offset, Rect;
import 'package:mountaya_geo/mountaya_geo.dart'
    show watermarkHeight, watermarkInset, watermarkWidth;

/// The frame the watermark is drawn in on a map whose safe area's top-left
/// corner stands at [corner] in it, in the map's logical pixels: its top-left
/// corner `watermarkInset` past [corner] on both axes, `watermarkWidth` wide
/// and `watermarkHeight` tall, as Geo's `organizationWatermark` places the
/// mark from that corner.
///
/// Nothing of the SDK's own lays over it, whether the map draws the mark or
/// not yet, so nothing moves as the read of its organization answers.
Rect watermarkFrame(Offset corner) => Rect.fromLTWH(
  corner.dx + watermarkInset,
  corner.dy + watermarkInset,
  watermarkWidth,
  watermarkHeight,
);
