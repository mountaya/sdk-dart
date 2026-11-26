import 'dart:math' as math;

import '../contracts/map_viewport.dart';
import '../contracts/pixel_padding.dart';
import '../contracts/zoom_bounds.dart';
import 'ground_meters_per_pixel.dart';

/// The viewport that fits [bounds] in a [canvas], `[width, height]` in screen
/// pixels, less its [padding] (`geo.camera.fit`).
///
/// It is computed rather than asked of a renderer, since a renderer's own fit
/// takes no zoom ceiling and may keep the bearing. The viewport faces north,
/// and a camera framing it keeps the pitch it has. [bounds] is
/// `[west, south, east, north]` in degrees, in the canonical form
/// `normalizeBoundingBox` writes; the fit does not normalise. [maxZoom] is the
/// fit's ceiling, the window's where it is `null`, and [window] the zoom
/// window the camera is held to.
///
/// The box is projected on the Web Mercator world, one tile of 512 pixels at
/// zoom 0, and the zoom is the highest at which that projection fits the
/// canvas less its padding: the base-2 logarithm of the lesser of the room
/// across over the box's projected width and the room down over its projected
/// height, each over the tile size. It is held under the fit's ceiling, then
/// within the window. The centre is the box's projected middle moved by half
/// the difference of opposite paddings, `(left - right) / 2` pixels west and
/// `(top - bottom) / 2` pixels north at the zoom the camera lands at, then
/// unprojected; a box of one point fits at every zoom and is framed at the
/// ceiling. A box across the antimeridian is centred past 180 where its middle
/// is, which a renderer reads as the same meridian.
///
/// `null` where the padding leaves the canvas no room, a canvas or a padding
/// that is no number included, and where the box is not four numbers or the
/// canvas not two. An edge of the box that is `NaN` is kept unknown: it
/// answers a viewport holding `NaN` rather than a guess.
MapViewport? cameraForBounds(
  List<double> bounds,
  List<double> canvas,
  ZoomBounds window, {
  PixelPadding padding = const PixelPadding.all(0),
  double? maxZoom,
}) {
  if (bounds.length != 4 || canvas.length != 2) return null;
  final roomX = canvas[0] - padding.left - padding.right;
  final roomY = canvas[1] - padding.top - padding.bottom;
  if (!(roomX > 0 && roomY > 0)) return null;

  // The box on the world square, which is one tile at zoom 0, from 0 at its
  // west and north edges to 1 at its east and south ones.
  final x0 = _worldX(bounds[0]);
  final x1 = _worldX(bounds[2]);
  final y0 = _worldY(bounds[3]);
  final y1 = _worldY(bounds[1]);
  final fits =
      math.log(
        math.min(roomX / (x1 - x0), roomY / (y1 - y0)) /
            webMercatorTileSizePixels,
      ) /
      math.ln2;
  final ceiling = math.min(maxZoom ?? window.maxZoom, window.maxZoom);
  final zoom = math.max(math.min(fits, ceiling), window.minZoom);

  // The inset an uneven padding leaves on one side moves the middle by half
  // the difference, in pixels at the zoom the camera lands at.
  final worldPixels = webMercatorTileSizePixels * math.pow(2, zoom);
  final x = (x0 + x1) / 2 - (padding.left - padding.right) / 2 / worldPixels;
  final y = (y0 + y1) / 2 - (padding.top - padding.bottom) / 2 / worldPixels;
  return MapViewport(center: [(x - 0.5) * 360, _latitudeAt(y)], zoom: zoom);
}

/// A longitude's place across the Web Mercator world, from 0 at -180 to 1 at
/// 180, past either where the longitude is.
double _worldX(double longitude) => longitude / 360 + 0.5;

/// A latitude's place down the Web Mercator world, from 0 at its north edge
/// to 1 at its south one: `0.5 - atanh(sin(latitude)) / 2π`.
double _worldY(double latitude) {
  final sine = math.sin(latitude * (math.pi / 180));
  return 0.5 - 0.5 * math.log((1 + sine) / (1 - sine)) / (2 * math.pi);
}

/// The latitude at a place down the Web Mercator world, the inverse of
/// [_worldY]: `asin(tanh(π(1 - 2y)))`, written as `atan(sinh(π(1 - 2y)))`.
double _latitudeAt(double y) {
  final t = math.pi * (1 - 2 * y);
  final sinh = (math.exp(t) - math.exp(-t)) / 2;
  return math.atan(sinh) * (180 / math.pi);
}
