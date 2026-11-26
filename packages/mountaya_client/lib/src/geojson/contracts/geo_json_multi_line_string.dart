part of 'geojson.dart';

/// Several lines held as one geometry, RFC 7946's `MultiLineString` (section 3.1.5).
final class GeoJsonMultiLineString extends GeoJsonGeometry {
  /// A `MultiLineString` of [coordinates].
  const GeoJsonMultiLineString(this.coordinates);

  /// The geometry's lines.
  final List<List<List<double>>> coordinates;

  @override
  String get type => 'MultiLineString';

  @override
  Map<String, Object?> toJson() => {'type': type, 'coordinates': coordinates};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoJsonMultiLineString &&
          _sameList(coordinates, other.coordinates));

  @override
  int get hashCode => Object.hash(type, _hashList(coordinates));

  @override
  String toString() => 'MultiLineString($coordinates)';
}
