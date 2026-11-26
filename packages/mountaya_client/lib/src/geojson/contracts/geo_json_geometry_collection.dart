part of 'geojson.dart';

/// Geometries of any kind held as one, RFC 7946's `GeometryCollection` (section 3.1.8).
final class GeoJsonGeometryCollection extends GeoJsonGeometry {
  /// A `GeometryCollection` of [geometries].
  const GeoJsonGeometryCollection(this.geometries);

  /// The geometry's geometries.
  final List<GeoJsonGeometry> geometries;

  @override
  String get type => 'GeometryCollection';

  @override
  Map<String, Object?> toJson() => {
    'type': type,
    'geometries': [for (final geometry in geometries) geometry.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonGeometryCollection &&
          _sameList(geometries, other.geometries));

  @override
  int get hashCode => Object.hash(type, _hashList(geometries));

  @override
  String toString() => 'GeometryCollection($geometries)';
}
