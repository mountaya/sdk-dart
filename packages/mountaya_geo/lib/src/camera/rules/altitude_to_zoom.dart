import 'dart:math' as math;

import 'camera_distance_pixels.dart';
import 'ground_meters_per_pixel.dart';
import 'held_within.dart';

/// The zoom an altitude that converts to none answers, the safe mid zoom
/// `geo/zoom-altitude.json` states.
const double _safeMidZoom = 12;

/// The greatest zoom an altitude converts to, the `zoomCeiling`
/// `geo/zoom-altitude.json` states.
const double _altitudeZoomCeiling = 16;

/// The least zoom an altitude converts to, the `zoomFloor`
/// `geo/zoom-altitude.json` states.
const double _altitudeZoomFloor = 4;

/// The Web Mercator zoom at which a camera [altitudeMeters] above the ground
/// it looks at, at [latitude] in degrees, shows that ground, on a canvas
/// [viewportHeightPixels] tall (`geo.camera.zoom-altitude`).
///
/// It is the zoom whose ground resolution, `groundMetersPerPixel` at the
/// latitude, spans the altitude across the camera's distance from the screen,
/// one and a half canvas heights, so the same altitude is a different zoom at
/// the equator and at sixty degrees. The answer is held within [4, 16], the
/// zooms a flight is framed at. An altitude that is no finite number above
/// zero, or a conversion that yields no finite zoom, answers the safe mid
/// zoom, 12. The inverse is `zoomToAltitude`.
double altitudeToZoom(
  double altitudeMeters,
  double latitude, {
  double viewportHeightPixels = defaultViewportHeightPixels,
}) {
  if (!(altitudeMeters.isFinite && altitudeMeters > 0)) return _safeMidZoom;
  final zoom =
      math.log(
        groundMetersPerPixel(0, latitude) *
            cameraDistancePixels(viewportHeightPixels) /
            altitudeMeters,
      ) /
      math.ln2;
  if (!zoom.isFinite) return _safeMidZoom;
  return heldWithin(zoom, _altitudeZoomFloor, _altitudeZoomCeiling);
}
