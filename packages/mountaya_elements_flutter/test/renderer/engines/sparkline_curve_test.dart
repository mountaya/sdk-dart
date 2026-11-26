import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonLineString;
import 'package:mountaya_elements_flutter/src/renderer/engines/sparkline_curve.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

ElevationSeries _series() => buildElevationSeries(
  const GeoJsonLineString([
    [6.0, 45.0, 1000],
    [6.01, 45.0, 1200],
    [6.02, 45.0, 1100],
  ]),
);

void main() {
  test('a series\' curve is built once and shared', () {
    final series = _series();
    final curve = SparklineCurve.of(series);
    expect(identical(SparklineCurve.of(series), curve), isTrue);
    expect(curve.domain, profileDomain(series));
    // Another series of the same line is another curve.
    expect(identical(SparklineCurve.of(_series()), curve), isFalse);
  });

  test('its paths are stretched once per box', () {
    final curve = SparklineCurve.of(_series());
    final scaled = curve.scaled(const Size(96, 24));
    expect(
      identical(curve.scaled(const Size(96, 24)).area, scaled.area),
      isTrue,
    );
    expect(
      identical(curve.scaled(const Size(96, 24)).line, scaled.line),
      isTrue,
    );
    final bounds = scaled.area.getBounds();
    expect(bounds.left, closeTo(0, 1e-6));
    expect(bounds.right, closeTo(96, 1e-6));
    expect(bounds.bottom, lessThanOrEqualTo(24 + 1e-6));

    final wider = curve.scaled(const Size(192, 24));
    expect(identical(wider.area, scaled.area), isFalse);
    expect(wider.area.getBounds().right, closeTo(192, 1e-6));
  });
}
