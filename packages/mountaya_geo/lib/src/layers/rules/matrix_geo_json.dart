import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import '../contracts/matrix_input.dart';
import '../contracts/matrix_result.dart';
import 'feature_kind_property.dart';
import 'matrix_line_width.dart';
import 'point_or_none.dart';

/// A matrix answer drawn as GeoJSON (`geo.layers.data-geojson`): one straight
/// `matrix-connector` line per solved pair of distinct locations of [input], of
/// the first metric it asked for, then one `matrix-location` point per
/// location.
///
/// A matrix answer holds no geometry, so the lines are drawn from the locations
/// the request listed.
///
/// A row of the grid is the location `sources` lists at its place, every
/// location where it lists none, and a column the one `destinations` lists,
/// so a subset grid draws from the right places. A cell the router could not
/// solve (`null`, or no finite number) and a location's pair with itself draw
/// nothing, nor does a metric this build does not know, which names no grid,
/// so the locations are drawn alone. A solved cell whose location is out of
/// the list counts toward the grid's extremes and draws nothing.
///
/// A connector's properties are `from` and `to` (the locations' places),
/// `metric`, `value`, `mtyaKind` and `mtyaWidth`, its [matrixLineWidth]
/// between the least and the greatest cost drawn; a location's are
/// `mtyaIndex` and `mtyaKind`, with no geometry where it names no place.
GeoJsonFeatureCollection matrixGeoJson(MatrixInput input, MatrixResult result) {
  final metric = input.metrics.firstOrNull ?? data_schema.MatrixMetric.duration;
  final grid = switch (metric) {
    data_schema.MatrixMetric.distance => result.distances,
    data_schema.MatrixMetric.duration => result.durations,
    _ => null,
  };
  final locations = input.locations;
  final everyLocation = [
    for (var index = 0; index < locations.length; index++) index,
  ];
  final sources = input.sources ?? everyLocation;
  final destinations = input.destinations ?? everyLocation;
  final solved = <(int, int, double)>[];
  var least = double.infinity;
  var greatest = double.negativeInfinity;
  for (final (row, from) in sources.indexed) {
    final cells = grid != null && row < grid.length ? grid[row] : null;
    for (final (column, to) in destinations.indexed) {
      final value = cells != null && column < cells.length
          ? cells[column]
          : null;
      if (value == null || !value.isFinite || from == to) continue;
      solved.add((from, to, value));
      if (value < least) least = value;
      if (value > greatest) greatest = value;
    }
  }
  List<double>? location(int index) =>
      index >= 0 && index < locations.length ? locations[index] : null;
  return GeoJsonFeatureCollection([
    for (final (from, to, value) in solved)
      if ((location(from), location(to)) case (final start?, final end?))
        GeoJsonFeature(
          geometry: GeoJsonLineString([start, end]),
          properties: {
            'from': from,
            'metric': metric.value,
            'to': to,
            'value': value,
            featureKindProperty: 'matrix-connector',
            featureWidthProperty: matrixLineWidth(value, least, greatest),
          },
        ),
    for (final (index, location) in locations.indexed)
      GeoJsonFeature(
        geometry: pointOrNone(location),
        properties: {
          featureIndexProperty: index,
          featureKindProperty: 'matrix-location',
        },
      ),
  ]);
}
