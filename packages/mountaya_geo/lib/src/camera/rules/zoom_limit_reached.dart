import '../contracts/zoom_bounds.dart';
import '../contracts/zoom_window_end.dart';

/// Which end of its zoom [window] a camera at [zoom] stands at
/// (`geo.camera.zoom-limit-reached`): the ceiling at it or above it, the floor
/// at it or below it, both in a window of one zoom, and neither otherwise.
///
/// The zoom is read unrounded, so a camera a fraction under the ceiling
/// stands at neither end; a renderer holds its camera within the window, and
/// a camera found past an end stands at that end. A zoom that is no number
/// stands at neither.
ZoomWindowEnd zoomLimitReached(double zoom, ZoomBounds window) {
  final atCeiling = zoom >= window.maxZoom;
  final atFloor = zoom <= window.minZoom;
  return switch ((atFloor, atCeiling)) {
    (true, true) => ZoomWindowEnd.both,
    (false, true) => ZoomWindowEnd.ceiling,
    (true, false) => ZoomWindowEnd.floor,
    (false, false) => ZoomWindowEnd.none,
  };
}
