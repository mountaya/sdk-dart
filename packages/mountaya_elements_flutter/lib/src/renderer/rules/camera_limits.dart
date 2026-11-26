import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:maplibre_gl/maplibre_gl.dart'
    show CameraPosition, CameraTargetBounds, MinMaxZoomPreference;
import 'package:mountaya_geo/mountaya_geo.dart' show ZoomBounds;

import 'pan_lock_min_zoom.dart';
import 'pan_lock_target_bounds.dart';

/// The camera's limits `maplibre_gl` is handed for a live map held to the zoom [window] and the pan
/// lock [lock], `[west, south, east, north]` in degrees, with the camera at [camera] on a canvas of
/// [canvas] logical pixels.
///
/// The zoom window's floor is raised to the zoom at which the canvas fits within the lock
/// (`panLockMinZoom`), and never above the window's ceiling, so the bounds the lock leaves the
/// camera's target (`panLockTargetBounds`) always hold a place where the screen stands within the
/// lock wherever the window lets it. No lock leaves the window as it is and the target free.
({MinMaxZoomPreference zoom, CameraTargetBounds target}) cameraLimits(
  ZoomBounds window,
  List<double>? lock,
  CameraPosition camera,
  Size canvas,
) {
  final floor = math.min(
    math.max(window.minZoom, panLockMinZoom(lock, canvas)),
    window.maxZoom,
  );
  return (
    zoom: MinMaxZoomPreference(floor, window.maxZoom),
    target: panLockTargetBounds(lock, camera, canvas),
  );
}
