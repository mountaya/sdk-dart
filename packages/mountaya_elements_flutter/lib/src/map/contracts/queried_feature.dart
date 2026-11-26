import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A feature a point query found on a map (`map.query.feature-shape`): a
/// GeoJSON feature, its id where its source gives it one, its properties and
/// its geometry, with the layer that drew it and the source layer it was read
/// from.
///
/// A renderer answers a feature as an object of its own, with its whole
/// layer, its source, a state and the tile it was cut from, which no host
/// reads and no second renderer has to give, so a query answers what every
/// renderer can. A feature two layers drew, a line and the casing under it,
/// is answered once for each, each naming its own [layer].
///
/// Its properties holding a list or an object are left out as it is built,
/// since a vector tile carries none and a GeoJSON source's is the renderer's
/// own encoding of it. Two are equal where every member is the same.
@immutable
final class QueriedFeature {
  /// A feature of [geometry] drawn by [layer], with the [properties] that
  /// hold a string, a number, a boolean or `null`.
  QueriedFeature({
    required Map<String, Object?> properties,
    required this.geometry,
    required this.layer,
    this.sourceLayer,
    this.id,
  }) : assert(
         id == null || id is String || id is num,
         'an id is text or a number',
       ),
       properties = Map.unmodifiable({
         for (final entry in properties.entries)
           if (entry.value is! List<Object?> &&
               entry.value is! Map<Object?, Object?>)
             entry.key: entry.value,
       });

  /// The feature's properties that hold a string, a number, a boolean or
  /// `null`.
  final Map<String, Object?> properties;

  /// The feature's geometry, as the renderer found it.
  final GeoJsonGeometry geometry;

  /// The id of the layer that drew the feature.
  final String layer;

  /// The source layer the feature was read from, where its layer reads a
  /// vector source, and `null` otherwise.
  final String? sourceLayer;

  /// The feature's own id, a `String` or a `num` as its source gives it, or
  /// `null` where it gives none.
  final Object? id;

  /// The feature as GeoJSON writes one, with the layer and the source layer
  /// that drew it.
  Map<String, Object?> toJson() => {
    'type': 'Feature',
    'id': ?id,
    'properties': properties,
    'geometry': geometry.toJson(),
    'layer': layer,
    'sourceLayer': ?sourceLayer,
  };

  @override
  bool operator ==(Object other) =>
      other is QueriedFeature &&
      geoEquals(other.id, id) &&
      geoEquals(other.properties, properties) &&
      geoEquals(other.geometry.toJson(), geometry.toJson()) &&
      other.layer == layer &&
      other.sourceLayer == sourceLayer;

  @override
  int get hashCode => Object.hash(
    geoHash(id),
    geoHash(properties),
    geoHash(geometry.toJson()),
    layer,
    sourceLayer,
  );

  @override
  String toString() =>
      'QueriedFeature(id: $id, properties: $properties, geometry: '
      '${geometry.toJson()}, layer: $layer, sourceLayer: $sourceLayer)';
}
