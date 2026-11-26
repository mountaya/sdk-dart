part of 'geojson.dart';

/// One position held as a geometry, RFC 7946's `Point` (section 3.1.2).
final class GeoJsonPoint extends GeoJsonGeometry {
  /// A `Point` of [coordinates].
  const GeoJsonPoint(this.coordinates);

  /// The geometry's position.
  final List<double> coordinates;

  @override
  String get type => 'Point';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonPoint && _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'Point($coordinates)';
}
