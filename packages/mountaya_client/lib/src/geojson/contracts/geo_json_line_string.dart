part of 'geojson.dart';

/// A line through two positions or more, RFC 7946's `LineString` (section 3.1.4).
final class GeoJsonLineString extends GeoJsonGeometry {
  /// A `LineString` of [coordinates].
  const GeoJsonLineString(this.coordinates);

  /// The geometry's positions, in order.
  final List<List<double>> coordinates;

  @override
  String get type => 'LineString';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonLineString && _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'LineString($coordinates)';
}
