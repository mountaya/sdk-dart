import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// How many comparisons a [_Probe] was asked since the test began.
int _comparisons = 0;

/// A property value that counts each comparison it is asked, standing for the work comparing a
/// feature does.
final class _Probe {
  @override
  bool operator ==(Object other) {
    _comparisons += 1;
    return other is _Probe;
  }

  @override
  int get hashCode => 0;
}

/// [count] features, each a place holding a [_Probe].
List<GeoJsonFeature> _features(int count) => [
  for (var index = 0; index < count; index += 1)
    GeoJsonFeature(
      geometry: GeoJsonPoint([6 + index / 1e4, 45]),
      properties: {'mtyaIndex': index, 'probe': _Probe()},
    ),
];

void main() {
  setUp(() => _comparisons = 0);

  test('a large collection compared with itself compares no feature', () {
    final collection = GeoJsonFeatureCollection(_features(10000));

    expect(collection == collection, isTrue);
    expect(_comparisons, 0);
  });

  test('a collection of the same features compares each, and reads nothing '
      'in a feature it holds again', () {
    final features = _features(10000);
    final collection = GeoJsonFeatureCollection(features);

    expect(collection == GeoJsonFeatureCollection(features), isTrue);
    expect(_comparisons, 0);
  });

  test('a collection of equal features compares every one', () {
    final collection = GeoJsonFeatureCollection(_features(100));
    final equal = GeoJsonFeatureCollection([
      for (final feature in collection.features)
        GeoJsonFeature(
          geometry: feature.geometry,
          properties: {...feature.properties, 'probe': _Probe()},
        ),
    ]);

    expect(collection == equal, isTrue);
    expect(_comparisons, 100);
    expect(collection.hashCode, equal.hashCode);
  });

  test('two collections differ where a feature or their order does', () {
    final features = _features(3);

    expect(
      GeoJsonFeatureCollection(features),
      isNot(GeoJsonFeatureCollection(features.reversed.toList())),
    );
    expect(
      GeoJsonFeatureCollection(features),
      isNot(GeoJsonFeatureCollection(features.take(2).toList())),
    );
  });
}
