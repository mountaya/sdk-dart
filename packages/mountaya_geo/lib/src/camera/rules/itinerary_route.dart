import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/route_geometry.dart';
import 'lines_of.dart';
import 'names_place.dart';

/// The one route a fly-through follows over an itinerary's [segments], or
/// over the one segment [segmentId] names; `null` names none, and flies them
/// all (`geo.camera.itinerary-route`).
///
/// The rule reads three fields of each itinerary segment: its `id`, its
/// `position` in the chain and its stored `geojson`. Every line
/// a segment holds is laid end to end, the segments in chain order and their
/// lines in the order their geometry writes them: a LineString is one line and
/// each line of a MultiLineString is one, a GeometryCollection holds the lines
/// of what it holds, and a MultiPoint, a directions segment's vias, is no line
/// and is left out, as is a segment with no geometry. A vertex that names no
/// place is left out with its elevation.
///
/// The route's line keeps each vertex's longitude and latitude. The first
/// vertex of each line after the first is a jump: the camera flies the leg
/// that reaches it, while the itinerary's distance charges nothing for it. The
/// elevations are the vertices' third values, stated only where every vertex
/// kept carries a finite one. The answer is `null` where fewer than two
/// vertices name a place: an unknown segment, segments holding no line, or a
/// single vertex, since a flight needs a direction.
RouteGeometry? itineraryRoute(
  List<rest_schema.ItinerarySegment> segments, {
  String? segmentId,
}) => _itineraryRoute([
  for (final segment in segments)
    (id: segment.id, position: segment.position, geojson: segment.geojson),
], segmentId: segmentId);

RouteGeometry? _itineraryRoute(
  List<({String id, int position, GeoJsonGeometry? geojson})> segments, {
  String? segmentId,
}) {
  final List<({String id, int position, GeoJsonGeometry? geojson})> flown;
  if (segmentId == null) {
    // The chain order; a sort that keeps the listed order of two segments at
    // one position.
    final indexed = [for (var i = 0; i < segments.length; i++) i];
    indexed.sort((a, b) {
      final byPosition = segments[a].position.compareTo(segments[b].position);
      return byPosition != 0 ? byPosition : a.compareTo(b);
    });
    flown = [for (final index in indexed) segments[index]];
  } else {
    flown = [
      for (final segment in segments)
        if (segment.id == segmentId) segment,
    ].take(1).toList();
  }
  final line = <List<double>>[];
  final elevations = <double>[];
  final jumps = <int>[];
  var everyVertexHasElevation = true;
  for (final segment in flown) {
    for (final vertices in linesOf(segment.geojson)) {
      var opensLine = true;
      for (final vertex in vertices) {
        if (!namesPlace(vertex)) continue;
        // The first vertex a line contributes is where the flight lands from
        // the line before.
        if (opensLine && line.isNotEmpty) jumps.add(line.length);
        opensLine = false;
        line.add([vertex[0], vertex[1]]);
        final elevation = vertex.length > 2 ? vertex[2] : double.nan;
        if (elevation.isFinite) {
          elevations.add(elevation);
        } else {
          everyVertexHasElevation = false;
        }
      }
    }
  }
  if (line.length < 2) return null;
  return RouteGeometry(
    line: line,
    elevations: everyVertexHasElevation ? elevations : const [],
    jumps: jumps,
  );
}
