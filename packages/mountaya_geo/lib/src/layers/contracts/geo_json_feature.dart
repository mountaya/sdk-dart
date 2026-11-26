import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart';

import '../../geodesy/rules/geo_equals.dart';

/// RFC 7946's `Feature`: a [geometry], `null` for a datum the answer placed
/// nowhere, and the [properties] a renderer's expressions read and a click
/// hands back, the datum itself and the drawing properties Geo stamps on it
/// (`geo.layers.data-geojson`).
///
/// Two are equal where they hold the same geometry and the same properties,
/// each number as every Geo value compares one; one is equal to itself
/// without anything in it compared.
@immutable
final class GeoJsonFeature {
  /// A feature at [geometry] carrying [properties], which it holds as given.
  GeoJsonFeature({
    required this.geometry,
    required Map<String, Object?> properties,
  }) : properties = Map.unmodifiable(properties);

  /// Where the feature is drawn, or `null` where its datum states no place.
  final GeoJsonGeometry? geometry;

  /// The feature's properties, as the JSON object a renderer takes, in the
  /// order the rule that drew it wrote them.
  final Map<String, Object?> properties;

  /// The feature as GeoJSON, the object a renderer's GeoJSON source takes.
  Map<String, Object?> toJson() => {
    'geometry': geometry?.toJson(),
    'properties': properties,
    'type': 'Feature',
  };

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      other is GeoJsonFeature &&
          other.geometry == geometry &&
          geoEquals(other.properties, properties);

  @override
  int get hashCode => Object.hash(geometry, geoHash(properties));

  @override
  String toString() => 'GeoJsonFeature($geometry, $properties)';
}
