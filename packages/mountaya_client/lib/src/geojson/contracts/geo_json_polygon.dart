part of 'geojson.dart';

/// An area bounded by an exterior ring and any holes inside it, RFC 7946's `Polygon`
/// (section 3.1.6).
final class GeoJsonPolygon extends GeoJsonGeometry {
  /// A `Polygon` of [coordinates].
  const GeoJsonPolygon(this.coordinates);

  /// The geometry's rings, the exterior first.
  final List<List<List<double>>> coordinates;

  @override
  String get type => 'Polygon';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonPolygon && _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'Polygon($coordinates)';
}
