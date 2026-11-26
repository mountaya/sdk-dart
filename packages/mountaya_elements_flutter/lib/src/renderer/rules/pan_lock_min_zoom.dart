import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:mountaya_geo/mountaya_geo.dart' show webMercatorTileSizePixels;

import 'map_libre_projection.dart';

/// The zoom at which a canvas of [canvas] logical pixels, facing north and looking straight down,
/// fits within the pan lock [lock], `[west, south, east, north]` in degrees, under which the
/// screen would show more than the lock holds; 0, MapLibre Native's floor, where there is no lock,
/// the lock spans nothing or the canvas has no area.
///
/// The live map raises its zoom window's floor to it, as `sdk-kotlin` raises its own, so that the
/// target bounds a lock leaves (`panLockTargetBounds`) always hold a place where the screen stands
/// within the lock.
double panLockMinZoom(List<double>? lock, Size canvas) {
  if (lock == null || lock.length < 4 || canvas.isEmpty) return 0;
  final across =
      (mercatorX(lock[2]) - mercatorX(lock[0])) * webMercatorTileSizePixels;
  final down =
      (mercatorY(lock[1]) - mercatorY(lock[3])) * webMercatorTileSizePixels;
  if (!(across > 0) || !(down > 0)) return 0;
  final zoom =
      math.log(math.max(canvas.width / across, canvas.height / down)) /
      math.ln2;
  return zoom.isFinite && zoom > 0 ? zoom : 0;
}
