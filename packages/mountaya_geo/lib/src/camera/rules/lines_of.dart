import 'package:mountaya_client/mountaya_client.dart';

/// The lines [geometry] holds, in the order it writes them, each a list of
/// positions.
///
/// A LineString is one line and each line of a MultiLineString is one, a
/// GeometryCollection holds the lines of what it holds at any depth, and a
/// point, a MultiPoint (a directions segment's vias) or a polygon is no line.
/// No geometry holds none. It is the one statement of what a line of an
/// itinerary is, which every walk of one reads.
List<List<List<double>>> linesOf(GeoJsonGeometry? geometry) =>
    switch (geometry) {
      null => const [],
      GeoJsonLineString(:final coordinates) => [coordinates],
      GeoJsonMultiLineString(:final coordinates) => coordinates,
      GeoJsonGeometryCollection(:final geometries) => [
        for (final member in geometries) ...linesOf(member),
      ],
      GeoJsonPoint() ||
      GeoJsonMultiPoint() ||
      GeoJsonPolygon() ||
      GeoJsonMultiPolygon() => const [],
    };
