import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show CameraPosition, CameraTargetBounds, LatLng, MinMaxZoomPreference;
import 'package:mountaya_elements_flutter/src/renderer/rules/camera_limits.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/pan_lock_min_zoom.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/pan_lock_target_bounds.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show ZoomBounds;

const List<double> _lock = [6.7, 45.8, 7.0, 46.0];
const Size _canvas = Size(400, 300);
const CameraPosition _camera = CameraPosition(
  target: LatLng(45.9, 6.85),
  zoom: 12,
);

void main() {
  test('no lock leaves the window as it is and the target free', () {
    const window = ZoomBounds(minZoom: 3, maxZoom: 18);
    final limits = cameraLimits(window, null, _camera, _canvas);
    expect(limits.zoom, const MinMaxZoomPreference(3, 18));
    expect(limits.target, CameraTargetBounds.unbounded);
  });

  test('a lock raises the floor to the zoom the canvas fits within it at', () {
    const window = ZoomBounds(minZoom: 0, maxZoom: 22);
    final fits = panLockMinZoom(_lock, _canvas);
    expect(fits, greaterThan(0));
    final limits = cameraLimits(window, _lock, _camera, _canvas);
    expect(limits.zoom, MinMaxZoomPreference(fits, 22));
    expect(limits.target, panLockTargetBounds(_lock, _camera, _canvas));
  });

  test('a floor already above the lock\'s zoom is kept', () {
    final above = panLockMinZoom(_lock, _canvas) + 1;
    final window = ZoomBounds(minZoom: above, maxZoom: 22);
    final limits = cameraLimits(window, _lock, _camera, _canvas);
    expect(limits.zoom, MinMaxZoomPreference(above, 22));
  });

  test('the raised floor never passes the ceiling', () {
    final ceiling = panLockMinZoom(_lock, _canvas) - 1;
    final window = ZoomBounds(minZoom: 0, maxZoom: ceiling);
    final limits = cameraLimits(window, _lock, _camera, _canvas);
    expect(limits.zoom, MinMaxZoomPreference(ceiling, ceiling));
  });
}
