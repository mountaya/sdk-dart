import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A property value that tells [compared] of each comparison it is asked.
final class _Probe {
  _Probe(this.compared);

  final void Function() compared;

  @override
  bool operator ==(Object other) {
    compared();
    return other is _Probe;
  }

  @override
  int get hashCode => 0;
}

void main() {
  test('compares its properties as every Geo value compares one', () {
    expect(
      GeoJsonFeature(
        geometry: const GeoJsonPoint([6, 45]),
        properties: {'value': double.nan},
      ),
      GeoJsonFeature(
        geometry: const GeoJsonPoint([6, 45]),
        properties: {'value': double.nan},
      ),
    );
    expect(
      GeoJsonFeature(geometry: null, properties: {'value': 0.0}),
      isNot(GeoJsonFeature(geometry: null, properties: {'value': -0.0})),
    );
  });

  test('a feature compared with itself reads nothing it holds', () {
    var comparisons = 0;
    final probe = _Probe(() => comparisons += 1);
    final feature = GeoJsonFeature(
      geometry: const GeoJsonPoint([6, 45]),
      properties: {
        for (var index = 0; index < 1000; index += 1) 'p$index': probe,
      },
    );

    expect(feature == feature, isTrue);
    expect(comparisons, 0);
    final equal = GeoJsonFeature(
      geometry: const GeoJsonPoint([6, 45]),
      properties: {
        for (final key in feature.properties.keys)
          key: _Probe(() => comparisons += 1),
      },
    );
    expect(feature == equal, isTrue);
    expect(
      comparisons,
      1000,
      reason: 'an equal one is read property by property',
    );
  });

  test('writes the GeoJSON a renderer takes, with no geometry as null', () {
    expect(
      GeoJsonFeature(geometry: null, properties: {'mtyaIndex': 0}).toJson(),
      {
        'geometry': null,
        'properties': {'mtyaIndex': 0},
        'type': 'Feature',
      },
    );
  });

  // `CONTRACT-GAPS.md` asks whether the order an object's members are written
  // in is part of the answer: a feature keeps the order its rule wrote, a
  // Dart map being a linked one, and is compared by key in any order.
  test('keeps its properties in the order written, and compares them in any '
      'order', () {
    final feature = GeoJsonFeature(
      geometry: null,
      properties: {'mtyaIndex': 0, 'kind': 'place'},
    );
    expect(feature.properties.keys, ['mtyaIndex', 'kind']);
    expect(
      feature,
      GeoJsonFeature(
        geometry: null,
        properties: {'kind': 'place', 'mtyaIndex': 0},
      ),
    );
  });
}
