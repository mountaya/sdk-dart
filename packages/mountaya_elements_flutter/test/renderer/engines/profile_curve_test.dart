import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonLineString;
import 'package:mountaya_elements_flutter/src/renderer/engines/profile_curve.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

ElevationSeries _series() => buildElevationSeries(
  const GeoJsonLineString([
    [6.0, 45.0, 1000],
    [6.01, 45.0, 1200],
    [6.02, 45.0, 1100],
  ]),
);

void main() {
  test('a curve is kept for its series, domain and window', () {
    final series = _series();
    final domain = profileDomain(series);
    final whole = ProfileRange(from: 0, to: series.totalDistance);
    final curve = ProfileCurve.of(series, domain, whole);
    expect(identical(ProfileCurve.of(series, domain, whole), curve), isTrue);
    expect(identical(curve.scrubColumns, curve.scrubColumns), isTrue);
    expect(curve.scrubColumns, scrubGrid(series.points, whole));

    // Another window is another curve, built in the first one's place.
    final half = ProfileRange(from: 0, to: series.totalDistance / 2);
    final narrowed = ProfileCurve.of(series, domain, half);
    expect(identical(narrowed, curve), isFalse);
    expect(identical(ProfileCurve.of(series, domain, half), narrowed), isTrue);
  });

  test('its paths are stretched once per box', () {
    final series = _series();
    final curve = ProfileCurve.of(
      series,
      profileDomain(series),
      ProfileRange(from: 0, to: series.totalDistance),
    );
    final scaled = curve.scaled(const Size(300, 120));
    expect(
      identical(curve.scaled(const Size(300, 120)).line, scaled.line),
      isTrue,
    );
    final bounds = scaled.area.getBounds();
    expect(bounds.left, closeTo(0, 1e-6));
    expect(bounds.right, closeTo(300, 1e-6));
  });
}
