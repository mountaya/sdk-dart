import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show CameraPosition, LatLng;
import 'package:mountaya_elements_flutter/src/renderer/rules/map_libre_projection.dart';

const Size _canvas = Size(1024, 512);

void main() {
  test('facing north from above, a degree is the Mercator world a 360th', () {
    final projection = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 0)),
      _canvas,
    );
    expect(projection.point([0, 0]), [512, 256]);
    expect(projection.point([90, 0])[0], closeTo(512 + 128, 1e-9));
    final north = projection.point([0, 45]);
    expect(north[0], closeTo(512, 1e-9));
    expect(north[1], lessThan(256));
    final back = projection.position(north);
    expect(back[0], closeTo(0, 1e-9));
    expect(back[1], closeTo(45, 1e-9));
  });

  test('a bearing turns the map, a pitch tilts it, and both read back', () {
    final turned = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 0), bearing: 90),
      _canvas,
    );
    // East faces up the canvas where the camera bears east.
    final east = turned.point([90, 0]);
    expect(east[0], closeTo(512, 1e-9));
    expect(east[1], closeTo(256 - 128, 1e-9));

    final tilted = mapLibreProjection(
      const CameraPosition(
        target: LatLng(45.83, 6.86),
        zoom: 12,
        bearing: 30,
        tilt: 60,
      ),
      _canvas,
    );
    expect(tilted.point([6.86, 45.83])[0], closeTo(512, 1e-6));
    expect(tilted.point([6.86, 45.83])[1], closeTo(256, 1e-6));
    for (final point in [
      [100.0, 400.0],
      [900.0, 300.0],
      [512.0, 100.0],
    ]) {
      final place = tilted.position(point);
      final drawn = tilted.point(place);
      expect(drawn[0], closeTo(point[0], 1e-6));
      expect(drawn[1], closeTo(point[1], 1e-6));
    }
    // Under a pitch, ground ahead is drawn smaller than ground behind.
    final ahead = tilted.position([512, 156]);
    final behind = tilted.position([512, 356]);
    final centre = tilted.position([512, 256]);
    expect(
      (ahead[1] - centre[1]).abs() > (behind[1] - centre[1]).abs(),
      isTrue,
    );
    // The sky above the horizon names no place.
    final steep = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 0), zoom: 3, tilt: 85),
      _canvas,
    );
    expect(steep.position([512, -10000])[0], isNaN);
  });

  test('a place across the antimeridian is drawn on the nearest copy', () {
    final projection = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 179), zoom: 4),
      _canvas,
    );
    expect(projection.point([-179, 0])[0], greaterThan(512));
  });

  test('a place or a canvas that names nothing answers no point', () {
    final projection = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 0)),
      _canvas,
    );
    expect(projection.point([double.nan, 0])[0], isNaN);
    expect(projection.point([0, 91])[0], isNaN);
    expect(projection.point([0])[0], isNaN);
    final empty = mapLibreProjection(
      const CameraPosition(target: LatLng(0, 0)),
      Size.zero,
    );
    expect(empty.position([0, 0])[0], isNaN);
  });
}
