import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/map_libre_projection.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/pan_lock_min_zoom.dart';

void main() {
  test('the zoom at which the canvas fits within the lock', () {
    const lock = [6.7, 45.8, 7.0, 46.0];
    const canvas = Size(400, 300);
    final zoom = panLockMinZoom(lock, canvas);
    final world = 512 * math.pow(2, zoom);
    final across = (mercatorX(lock[2]) - mercatorX(lock[0])) * world;
    final down = (mercatorY(lock[1]) - mercatorY(lock[3])) * world;
    // At that zoom the canvas fills the lock on one axis and fits on the other.
    expect(
      math.max(canvas.width / across, canvas.height / down),
      closeTo(1, 1e-9),
    );
    expect(across, greaterThanOrEqualTo(canvas.width - 1e-6));
    expect(down, greaterThanOrEqualTo(canvas.height - 1e-6));
  });

  test('no lock, a lock spanning nothing or a canvas with none is 0', () {
    expect(panLockMinZoom(null, const Size(400, 300)), 0);
    expect(
      panLockMinZoom(const [6.7, 45.8, 6.7, 46.0], const Size(400, 300)),
      0,
    );
    expect(panLockMinZoom(const [6.7, 45.8, 7.0, 46.0], Size.zero), 0);
    // A lock wider than the world at zoom 0 asks no zoom under the floor.
    expect(panLockMinZoom(const [-180, -85, 180, 85], const Size(100, 100)), 0);
  });
}
