part of 'geojson.dart';

/// Several positions held as one geometry, RFC 7946's `MultiPoint` (section 3.1.3).
final class GeoJsonMultiPoint extends GeoJsonGeometry {
  /// A `MultiPoint` of [coordinates].
  const GeoJsonMultiPoint(this.coordinates);

  /// The geometry's positions.
  final List<List<double>> coordinates;

  @override
  String get type => 'MultiPoint';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonMultiPoint && _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'MultiPoint($coordinates)';
}
