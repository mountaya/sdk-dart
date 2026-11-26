import 'dart:math' as math;

import 'ground_meters_per_pixel.dart';

/// The highest zoom a device fix is framed at, the `maxZoom`
/// `geo/accuracy-bounds.json` declares: a fix precise to a few meters frames a
/// street rather than a doorway.
const double locateMaxZoom = 16;

/// The box a device fix is framed by: the square around [position],
/// `[longitude, latitude]`, that its accuracy radius spans, [radiusMeters]
/// how far from it the device may stand, as `[west, south, east, north]`
/// (`geo.camera.accuracy-bounds`).
///
/// The radius is an arc of the Web Mercator sphere's circumference, the
/// sphere the camera frames the box on, so the box spans 360 times the radius
/// over the circumference in degrees of latitude either side of the fix, and
/// that over the cosine of the latitude in degrees of longitude. A camera
/// framing it fits it at [locateMaxZoom] at most. A fix of no accuracy is the
/// box of its position alone, and a box across the antimeridian keeps its east
/// edge past 180. Nothing is refused: a position that names no place, or a
/// radius that is no number, answers the box its numbers give.
List<double> accuracyBounds(List<double> position, double radiusMeters) {
  final longitude = position.isNotEmpty ? position[0] : double.nan;
  final latitude = position.length > 1 ? position[1] : double.nan;
  final latitudeSpan = radiusMeters / (webMercatorCircumferenceMeters / 360);
  final longitudeSpan = latitudeSpan / math.cos(latitude * (math.pi / 180));
  return [
    longitude - longitudeSpan,
    latitude - latitudeSpan,
    longitude + longitudeSpan,
    latitude + latitudeSpan,
  ];
}
