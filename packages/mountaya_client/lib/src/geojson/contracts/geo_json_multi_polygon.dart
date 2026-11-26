part of 'geojson.dart';

/// Several areas held as one geometry, RFC 7946's `MultiPolygon` (section 3.1.7).
final class GeoJsonMultiPolygon extends GeoJsonGeometry {
  /// A `MultiPolygon` of [coordinates].
  const GeoJsonMultiPolygon(this.coordinates);

  /// The geometry's polygons.
  final List<List<List<List<double>>>> coordinates;

  @override
  String get type => 'MultiPolygon';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonMultiPolygon &&
          _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'MultiPolygon($coordinates)';
}
