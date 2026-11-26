/// The canvas height, in screen pixels, a camera's altitude and zoom are
/// converted at where the caller names none, the `defaultViewportHeightPx`
/// `geo/zoom-altitude.json` declares: a nominal canvas, so a conversion needs
/// no live map.
const double defaultViewportHeightPixels = 800;

/// The camera's distance from the screen in canvas heights,
/// `1 / (2 × tan(fov / 2))` for a vertical field of view of about 36.87
/// degrees, the renderer's default: the `fieldOfViewFactor`
/// `geo/zoom-altitude.json` states.
const double _fieldOfViewDistanceFactor = 1.5;

/// The camera's distance from the screen, in screen pixels, for a canvas
/// [viewportHeightPixels] tall: the height the perspective model scales an
/// altitude to ground by.
///
/// A height that is not a finite number above zero is no canvas, and the
/// nominal one is read instead.
double cameraDistancePixels(double viewportHeightPixels) {
  final height = viewportHeightPixels.isFinite && viewportHeightPixels > 0
      ? viewportHeightPixels
      : defaultViewportHeightPixels;
  return height * _fieldOfViewDistanceFactor;
}
