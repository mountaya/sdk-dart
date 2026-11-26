/// The GeoJSON geometries of RFC 7946, declared once by hand: RFC 7946 rather than a bundle is
/// their definition, and a geometry read from REST and one read from the Data API are one Dart
/// type (SPEC.md section 3).
///
/// The family is closed, a `sealed` class over the seven geometries, since RFC 7946 fixes them
/// and the Data API refuses any other `type`; it is one library, its members in part files.
library;

part 'geo_json_geometry_collection.dart';
part 'geo_json_line_string.dart';
part 'geo_json_multi_line_string.dart';
part 'geo_json_multi_point.dart';
part 'geo_json_multi_polygon.dart';
part 'geo_json_point.dart';
part 'geo_json_polygon.dart';

/// A geometry as RFC 7946 writes it: a point, a line, a polygon, one of their multi forms, or a
/// collection of geometries.
///
/// Two geometries are equal where they are of one `type` and hold equal positions in the same
/// order. A geometry is equal to itself before any of its positions is read, so a map that diffs a
/// value it drew before against itself, on every redraw, reads none of them.
sealed class GeoJsonGeometry {
  const GeoJsonGeometry();

  /// The geometry's `type`, as RFC 7946 spells it.
  String get type;

  /// The geometry [json] describes.
  ///
  /// Throws a [FormatException] for a `type` RFC 7946 does not define or a member that does not
  /// read.
  static GeoJsonGeometry fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw FormatException('a geometry is an object', json);
    }
    return switch (json['type']) {
      'Point' => GeoJsonPoint(_position(json['coordinates'])),
      'MultiPoint' => GeoJsonMultiPoint(_positions(json['coordinates'])),
      'LineString' => GeoJsonLineString(_positions(json['coordinates'])),
      'MultiLineString' => GeoJsonMultiLineString(_rings(json['coordinates'])),
      'Polygon' => GeoJsonPolygon(_rings(json['coordinates'])),
      'MultiPolygon' => GeoJsonMultiPolygon([
        for (final polygon in _list(json['coordinates'])) _rings(polygon),
      ]),
      'GeometryCollection' => GeoJsonGeometryCollection([
        for (final geometry in _list(json['geometries']))
          GeoJsonGeometry.fromJson(geometry),
      ]),
      final other => throw FormatException(
        'not a GeoJSON geometry type',
        other,
      ),
    };
  }

  /// The geometry as GeoJSON.
  Map<String, Object?> toJson();
}

List<Object?> _list(Object? json) {
  if (json is List<Object?>) return json;
  throw FormatException('expected an array', json);
}

List<double> _position(Object? json) => [
  for (final value in _list(json))
    if (value is num)
      value.toDouble()
    else
      throw FormatException('a coordinate is a number', value),
];

List<List<double>> _positions(Object? json) => [
  for (final item in _list(json)) _position(item),
];

List<List<List<double>>> _rings(Object? json) => [
  for (final item in _list(json)) _positions(item),
];

/// Whether [a] and [b] hold equal items in the same order, a list within them compared the same way.
///
/// A list is the same as itself before any item of it is read, so a geometry compared with one
/// that shares its coordinates reads none of them.
bool _sameList(List<Object?> a, List<Object?> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x is List<Object?> && y is List<Object?>) {
      if (!_sameList(x, y)) return false;
    } else if (x is GeoJsonGeometry && y is GeoJsonGeometry) {
      if (x != y) return false;
    } else if (x != y) {
      return false;
    }
  }
  return true;
}

int _hashList(List<Object?> list) => Object.hashAll([
  for (final item in list) item is List<Object?> ? _hashList(item) : item,
]);
