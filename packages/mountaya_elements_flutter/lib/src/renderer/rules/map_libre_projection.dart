import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:maplibre_gl/maplibre_gl.dart' show CameraPosition;
import 'package:mountaya_geo/mountaya_geo.dart'
    show webMercatorMaxLatitude, webMercatorTileSizePixels;

import '../../edit/contracts/screen_projection.dart';

/// MapLibre Native's field of view, in radians: the angle its camera sees the
/// canvas's height under, which sets how far the camera stands from the
/// centre of the canvas, one and a half heights.
const double mapLibreFieldOfView = 0.6435011087932844;

/// What a projection answers for a position or a point it cannot place.
const List<double> _noPoint = [double.nan, double.nan];

/// The projection MapLibre Native draws a map through with its camera at
/// [camera] on a canvas of [canvas], in logical pixels, from a position to
/// the point of the canvas it is drawn at and back.
///
/// It is MapLibre Native's own: the Web Mercator world 512 pixels across at
/// zoom 0, turned by the camera's bearing about the canvas's centre and seen
/// under its pitch by a camera one and a half canvas heights from the centre,
/// with no inset. A position is drawn at the copy of the world nearest the
/// centre, as the map draws it. A position that is not two finite numbers
/// with a latitude within the poles, a point that is not two finite numbers
/// or lies above the horizon, and a canvas with no area answer `[NaN, NaN]`.
///
/// `maplibre_gl` answers a projection asynchronously and a map engine asks
/// for one synchronously, so the renderer reads it here from the camera
/// `maplibre_gl` last reported.
ScreenProjection mapLibreProjection(CameraPosition camera, Size canvas) {
  final width = canvas.width;
  final height = canvas.height;
  final world = webMercatorTileSizePixels * math.pow(2, camera.zoom);
  final centreX = mercatorX(camera.target.longitude) * world;
  final centreY = mercatorY(camera.target.latitude) * world;
  final bearing = camera.bearing * math.pi / 180;
  final pitch = camera.tilt * math.pi / 180;
  final distance = 0.5 * height / math.tan(mapLibreFieldOfView / 2);
  final isPlaced =
      width > 0 &&
      height > 0 &&
      world.isFinite &&
      centreX.isFinite &&
      centreY.isFinite &&
      bearing.isFinite &&
      pitch.isFinite;

  List<double> point(List<double> position) {
    if (!isPlaced || position.length < 2) return _noPoint;
    final longitude = position[0];
    final latitude = position[1];
    if (!longitude.isFinite ||
        !latitude.isFinite ||
        latitude < -90 ||
        latitude > 90) {
      return _noPoint;
    }
    var across = mercatorX(longitude) * world - centreX;
    // The copy of the world nearest the centre is the one drawn there.
    across -= world * (across / world).roundToDouble();
    final up = centreY - mercatorY(latitude) * world;
    final right = across * math.cos(bearing) - up * math.sin(bearing);
    final ahead = across * math.sin(bearing) + up * math.cos(bearing);
    final depth = distance + ahead * math.sin(pitch);
    if (!(depth > 0)) return _noPoint;
    final scale = distance / depth;
    return [
      width / 2 + right * scale,
      height / 2 - ahead * math.cos(pitch) * scale,
    ];
  }

  List<double> position(List<double> drawn) {
    if (!isPlaced || drawn.length < 2) return _noPoint;
    final x = drawn[0];
    final y = drawn[1];
    if (!x.isFinite || !y.isFinite) return _noPoint;
    final right = x - width / 2;
    final raised = height / 2 - y;
    final denominator = distance * math.cos(pitch) - raised * math.sin(pitch);
    // A point at or above the horizon names no place on the ground.
    if (!(denominator > 0)) return _noPoint;
    final ahead = raised * distance / denominator;
    final depth = distance + ahead * math.sin(pitch);
    final across = right * depth / distance;
    final east = across * math.cos(bearing) + ahead * math.sin(bearing);
    final north = -across * math.sin(bearing) + ahead * math.cos(bearing);
    final worldX = (centreX + east) / world;
    final worldY = (centreY - north) / world;
    return [worldX * 360 - 180, mercatorLatitude(worldY)];
  }

  return ScreenProjection(point: point, position: position);
}

/// A longitude's place across the Web Mercator world, from 0 at -180 to 1 at
/// 180, and past 1 for a longitude past 180, as a box crossing the
/// antimeridian writes its east edge.
double mercatorX(double longitude) => (longitude + 180) / 360;

/// A latitude's place down the Web Mercator world, from 0 at its north edge
/// to 1 at its south one, a latitude past the world's edge held at it.
double mercatorY(double latitude) {
  final held = latitude.clamp(-webMercatorMaxLatitude, webMercatorMaxLatitude);
  final sine = math.sin(held * math.pi / 180);
  return 0.5 - math.log((1 + sine) / (1 - sine)) / (4 * math.pi);
}

/// The latitude at [worldY], a place down the Web Mercator world, the inverse
/// of [mercatorY].
double mercatorLatitude(double worldY) {
  final angle = math.pi * (1 - 2 * worldY);
  final sinh = (math.exp(angle) - math.exp(-angle)) / 2;
  return math.atan(sinh) * 180 / math.pi;
}
