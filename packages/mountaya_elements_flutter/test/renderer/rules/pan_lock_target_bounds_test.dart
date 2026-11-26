import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show CameraPosition, CameraTargetBounds, LatLng;
import 'package:mountaya_elements_flutter/src/renderer/rules/map_libre_projection.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/pan_lock_target_bounds.dart';

const List<double> _lock = [6.7, 45.8, 7.0, 46.0];
const Size _canvas = Size(400, 300);

/// Whether every corner of the canvas, with the camera's target at [target], shows a place within
/// [_lock], to a hair.
bool _shownWithin(LatLng target, CameraPosition camera) {
  final projection = mapLibreProjection(
    CameraPosition(
      target: target,
      zoom: camera.zoom,
      bearing: camera.bearing,
      tilt: camera.tilt,
    ),
    _canvas,
  );
  const hair = 1e-9;
  for (final point in [
    [0.0, 0.0],
    [_canvas.width, 0.0],
    [0.0, _canvas.height],
    [_canvas.width, _canvas.height],
  ]) {
    final [longitude, latitude] = projection.position(point);
    if (longitude < _lock[0] - hair ||
        longitude > _lock[2] + hair ||
        latitude < _lock[1] - hair ||
        latitude > _lock[3] + hair) {
      return false;
    }
  }
  return true;
}

void main() {
  test('no lock holds nothing', () {
    const camera = CameraPosition(target: LatLng(45.9, 6.85), zoom: 12);
    expect(
      panLockTargetBounds(null, camera, _canvas),
      CameraTargetBounds.unbounded,
    );
  });

  test('the screen shows the lock to its edges and nothing past them', () {
    for (final camera in const [
      CameraPosition(target: LatLng(45.9, 6.85), zoom: 12),
      CameraPosition(target: LatLng(45.9, 6.85), zoom: 13, bearing: 40),
      CameraPosition(target: LatLng(45.9, 6.85), zoom: 13, tilt: 45),
    ]) {
      final bounds = panLockTargetBounds(_lock, camera, _canvas).bounds;
      expect(bounds, isNotNull);
      final southwest = bounds?.southwest ?? const LatLng(0, 0);
      final northeast = bounds?.northeast ?? const LatLng(0, 0);
      // Narrower than the lock: the target is held off its edges.
      expect(southwest.longitude, greaterThan(_lock[0]));
      expect(northeast.longitude, lessThan(_lock[2]));
      expect(southwest.latitude, greaterThan(_lock[1]));
      expect(northeast.latitude, lessThan(_lock[3]));
      // At each corner of the bounds, what the screen shows stays within the lock.
      for (final target in [
        southwest,
        northeast,
        LatLng(southwest.latitude, northeast.longitude),
        LatLng(northeast.latitude, southwest.longitude),
      ]) {
        expect(
          _shownWithin(target, camera),
          isTrue,
          reason: '$camera at $target',
        );
      }
    }
  });

  test(
    'a lock the screen cannot fit within holds its target at its middle',
    () {
      const camera = CameraPosition(target: LatLng(45.9, 6.85), zoom: 6);
      final bounds = panLockTargetBounds(_lock, camera, _canvas).bounds;
      expect(bounds?.southwest.longitude, closeTo(6.85, 1e-6));
      expect(bounds?.northeast.longitude, closeTo(6.85, 1e-6));
      expect(bounds?.southwest.latitude, bounds?.northeast.latitude);
    },
  );

  test('a canvas with no area holds the target within the lock', () {
    const camera = CameraPosition(target: LatLng(45.9, 6.85), zoom: 12);
    final bounds = panLockTargetBounds(_lock, camera, Size.zero).bounds;
    expect(bounds?.southwest.longitude, closeTo(_lock[0], 1e-9));
    expect(bounds?.northeast.latitude, closeTo(_lock[3], 1e-9));
  });
}
