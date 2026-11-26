import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A matrix request over [locations], of its [sources] where it lists them.
MatrixInput _input(List<List<double>> locations, {List<int>? sources}) =>
    MatrixInput(
      activity: data_schema.ActivitySlug.hikingAndTrail,
      locations: locations,
      sources: sources,
      metrics: const [data_schema.MatrixMetric.duration],
    );

/// The connectors [drawn] holds, as `from`, `to` and their width.
List<(Object?, Object?, Object?)> _connectors(GeoJsonFeatureCollection drawn) =>
    [
      for (final feature in drawn.features)
        if (feature.properties[featureKindProperty] == 'matrix-connector')
          (
            feature.properties['from'],
            feature.properties['to'],
            feature.properties[featureWidthProperty],
          ),
    ];

/// `geo.layers.data-geojson` states both edges in its cases, a cell that is no
/// finite number and a solved cell out of the list; these hold them on the rule
/// alone, beside the conformance runner.
void main() {
  const locations = [
    [6.0, 45.0],
    [6.1, 45.1],
    [6.2, 45.2],
  ];

  test('a cell that is no finite number is unsolved and draws nothing', () {
    final drawn = matrixGeoJson(
      _input(locations),
      const MatrixResult(
        durations: [
          [0, double.nan, 60],
          [double.infinity, 0, 240],
          [double.negativeInfinity, 150, 0],
        ],
      ),
    );
    expect(_connectors(drawn), [(0, 2, 1.0), (1, 2, 6.0), (2, 1, 3.5)]);
  });

  test('a solved cell whose location is out of the list counts toward the '
      'extremes and draws nothing', () {
    // The source at 5 names no location: its cell of 300 draws nothing and
    // still sets the dearest cost, so 100 draws between the two widths.
    final drawn = matrixGeoJson(
      _input(locations.sublist(0, 2), sources: const [0, 5]),
      const MatrixResult(
        durations: [
          [0, 100],
          [300, 50],
        ],
      ),
    );
    expect(_connectors(drawn), [(0, 1, 2.0)]);
    expect(
      drawn.features.where(
        (feature) =>
            feature.properties[featureKindProperty] == 'matrix-location',
      ),
      hasLength(2),
    );
  });
}
