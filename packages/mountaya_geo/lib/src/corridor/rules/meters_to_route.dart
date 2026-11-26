import 'package:mountaya_client/mountaya_client.dart';

import '../../camera/rules/names_place.dart';
import '../contracts/segment_foot.dart';
import 'foot_around.dart';
import 'meters_per_degree_mean_sphere.dart';

/// The shortest distance in meters from [point] to any segment of any of
/// [lines], the measure a corridor around an itinerary is tested by
/// (`geo.corridor.meters-to-route`).
///
/// Each segment is projected into a local plane centred on the point, a
/// degree of latitude the mean sphere's and a degree of longitude that times
/// the cosine of the point's latitude, and measured with the clamped segment
/// distance. A longitude is read as an angle: a segment's first end is placed
/// the short way round from the point and its second the short way round from
/// the first, so a segment stays in one piece, and where it runs past the
/// meridian half a turn from the point its far stretch is measured from the
/// point a turn the other way.
///
/// A vertex that names no place ends no segment: the segment runs from the
/// vertex before it that names a place to the next one that does. With no
/// segment to measure to, and for a point that names no place, the answer is
/// [double.infinity], which every corridor width refuses.
double metersToRoute(List<double> point, List<GeoJsonLineString> lines) {
  if (!namesPlace(point)) return double.infinity;
  final metersPerDegreeLongitude = metersPerDegreeLongitudeAt(point[1]);
  final foot = SegmentFoot();
  var nearest = double.infinity;
  for (final line in lines) {
    List<double>? previous;
    for (final vertex in line.coordinates) {
      if (!namesPlace(vertex)) continue;
      final from = previous;
      previous = vertex;
      if (from == null) continue;
      footAround(
        foot,
        point[0],
        point[1],
        metersPerDegreeLongitude,
        from[0],
        from[1],
        vertex[0],
        vertex[1],
      );
      if (foot.distance < nearest) nearest = foot.distance;
    }
  }
  return nearest;
}
