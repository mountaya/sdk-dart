import 'dart:math' as math;

/// The circumference of the Web Mercator sphere at the equator, in meters,
/// the `webMercatorCircumferenceMeters` `geo/pixel-padding.json` declares:
/// the sphere a renderer resolves pixels on, which is not the mean sphere a
/// distance on the ground is measured on.
const double webMercatorCircumferenceMeters = 40075016.686;

/// The side of one tile of the renderer's world, in screen pixels, the
/// `tileSizePx` `geo/pixel-padding.json` and `geo/camera-fit.json` declare:
/// at zoom 0 the whole world is one tile this wide.
const double webMercatorTileSizePixels = 512;

/// The latitude, north and south, past which Web Mercator draws nothing, the
/// `webMercatorMaxLatitude` `geo/pixel-padding.json` and
/// `geo/normalize-bounding-box.json` declare.
const double webMercatorMaxLatitude = 85.051129;

/// The Web Mercator ground resolution at [zoom] and [latitude], in degrees:
/// the meters of ground one screen pixel spans,
/// `40075016.686 × cos(latitude) / (512 × 2^zoom)`.
///
/// Every conversion between screen pixels and ground distance in Geo goes
/// through it (`geo.camera.zoom-altitude`, `geo.camera.pixel-padding`). A
/// zoom that is no finite number spans no ground and answers 0. A latitude is
/// read as written: past a pole the cosine, and so the answer, is negative,
/// and a latitude that is `NaN` answers `NaN`; a caller that needs a positive
/// resolution holds the latitude within [webMercatorMaxLatitude] first.
double groundMetersPerPixel(double zoom, double latitude) {
  if (!zoom.isFinite) return 0;
  return webMercatorCircumferenceMeters *
      math.cos(latitude * (math.pi / 180)) /
      (webMercatorTileSizePixels * math.pow(2, zoom));
}
