import 'package:meta/meta.dart';

import 'geo_json_feature.dart';

/// RFC 7946's `FeatureCollection`: the [features] a renderer draws from one
/// source, in the order they draw (`geo.layers.data-geojson`).
///
/// Two are equal where they hold the same features in the same order, a
/// feature equal to itself without anything in it compared; one is equal to
/// itself without a feature compared.
@immutable
final class GeoJsonFeatureCollection {
  /// A collection of [features], which it holds as given.
  GeoJsonFeatureCollection(List<GeoJsonFeature> features)
    : features = List.unmodifiable(features);

  /// The features, in order.
  final List<GeoJsonFeature> features;

  /// The collection as GeoJSON, the object a renderer's GeoJSON source takes.
  Map<String, Object?> toJson() => {
    'features': [for (final feature in features) feature.toJson()],
    'type': 'FeatureCollection',
  };

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    if (other is! GeoJsonFeatureCollection ||
        other.features.length != features.length) {
      return false;
    }
    for (var index = 0; index < features.length; index++) {
      if (other.features[index] != features[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(features);

  @override
  String toString() => 'GeoJsonFeatureCollection($features)';
}
