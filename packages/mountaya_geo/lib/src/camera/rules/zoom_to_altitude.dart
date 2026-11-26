import 'camera_distance_pixels.dart';
import 'ground_meters_per_pixel.dart';

/// The altitude a zoom that converts to none answers, the safe mid altitude
/// `geo/zoom-altitude.json` states.
const double _safeMidAltitudeMeters = 1000;

/// The altitude in meters, above the ground it looks at, at which a camera at
/// [latitude] in degrees shows that ground at the Web Mercator [zoom], on a
/// canvas [viewportHeightPixels] tall (`geo.camera.zoom-altitude`).
///
/// It is the ground resolution, `groundMetersPerPixel` at the zoom and the
/// latitude, across the camera's distance from the screen, one and a half
/// canvas heights: the inverse of `altitudeToZoom`, holding the altitude to no
/// range. A zoom that is no finite number, or a conversion that yields no
/// altitude above zero, answers the safe mid altitude, 1,000 m.
double zoomToAltitude(
  double zoom,
  double latitude, {
  double viewportHeightPixels = defaultViewportHeightPixels,
}) {
  if (!zoom.isFinite) return _safeMidAltitudeMeters;
  final altitude =
      groundMetersPerPixel(zoom, latitude) *
      cameraDistancePixels(viewportHeightPixels);
  return altitude.isFinite && altitude > 0 ? altitude : _safeMidAltitudeMeters;
}
