import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:maplibre_gl/maplibre_gl.dart'
    show CameraPosition, CameraTargetBounds, LatLng, LatLngBounds;

import 'map_libre_projection.dart';

/// The bounds `maplibre_gl` holds a camera's target within so that what the screen shows stays
/// within the pan lock [lock], `[west, south, east, north]` in degrees, with the camera at
/// [camera] on a canvas of [canvas] logical pixels.
///
/// `maplibre_gl` holds the camera's target and never the screen, so the lock is narrowed on each
/// side by how far the canvas reaches from the target that way, read through MapLibre Native's own
/// projection (`mapLibreProjection`) at the camera's zoom, bearing and pitch: the four corners of
/// the canvas placed on the map, and the box they span measured on Web Mercator. That is what
/// `sdk-swift` holds through MapLibre's `maximumScreenBounds` and `sdk-kotlin` through the target
/// bounds it narrows at each move. A pitch that lifts a corner over the horizon is read looking
/// straight down. Where the canvas reaches farther than the lock across or down, the target is
/// held where what the screen shows is centred on the lock that way.
///
/// No lock holds nothing, and a canvas with no area holds the target alone within the lock. A
/// lock crossing the antimeridian, its east edge past 180, is read as written.
CameraTargetBounds panLockTargetBounds(
  List<double>? lock,
  CameraPosition camera,
  Size canvas,
) {
  if (lock == null || lock.length < 4) return CameraTargetBounds.unbounded;
  final reach = _reach(camera, canvas);
  final (west, east) = _narrowed(
    mercatorX(lock[0]) + reach.left,
    mercatorX(lock[2]) - reach.right,
  );
  final (north, south) = _narrowed(
    mercatorY(lock[3]) + reach.up,
    mercatorY(lock[1]) - reach.down,
  );
  return CameraTargetBounds(
    LatLngBounds(
      southwest: LatLng(mercatorLatitude(south), west * 360 - 180),
      northeast: LatLng(mercatorLatitude(north), east * 360 - 180),
    ),
  );
}

/// How far the canvas reaches from the camera's target on each side, as places across and down
/// the Web Mercator world, none where the canvas has no area or no corner of it names a place.
({double left, double right, double up, double down}) _reach(
  CameraPosition camera,
  Size canvas,
) {
  const none = (left: 0.0, right: 0.0, up: 0.0, down: 0.0);
  if (canvas.isEmpty) return none;
  final corners =
      _corners(camera, canvas) ??
      _corners(
        CameraPosition(
          target: camera.target,
          zoom: camera.zoom,
          bearing: camera.bearing,
        ),
        canvas,
      );
  if (corners == null) return none;
  final x = mercatorX(camera.target.longitude);
  final y = mercatorY(camera.target.latitude);
  var reach = none;
  for (final corner in corners) {
    final across = mercatorX(corner[0]) - x;
    final down = mercatorY(corner[1]) - y;
    reach = (
      left: math.max(reach.left, -across),
      right: math.max(reach.right, across),
      up: math.max(reach.up, -down),
      down: math.max(reach.down, down),
    );
  }
  return reach;
}

/// The places on the map the canvas's four corners show with the camera at [camera], or `null`
/// where one of them names none, over the horizon.
List<List<double>>? _corners(CameraPosition camera, Size canvas) {
  final projection = mapLibreProjection(camera, canvas);
  final corners = [
    for (final point in [
      [0.0, 0.0],
      [canvas.width, 0.0],
      [0.0, canvas.height],
      [canvas.width, canvas.height],
    ])
      projection.position(point),
  ];
  final placed = corners.every(
    (corner) => corner.length > 1 && corner[0].isFinite && corner[1].isFinite,
  );
  return placed ? corners : null;
}

/// The span from [low] to [high], or the one place halfway between them where the span is empty.
(double, double) _narrowed(double low, double high) {
  if (low <= high) return (low, high);
  final middle = (low + high) / 2;
  return (middle, middle);
}
