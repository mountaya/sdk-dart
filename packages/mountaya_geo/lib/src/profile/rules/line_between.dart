import 'dart:math' as math;

import 'package:mountaya_client/mountaya_client.dart';

import '../../longitude/rules/longitude_delta.dart';
import '../../longitude/rules/wrap_longitude_past_range.dart';
import '../contracts/elevation_point.dart';
import 'elevation_at.dart';

/// The stretch of an itinerary between [from] and [to] meters from its start,
/// cut from the samples of its series, [points], as the line a map lights
/// (`geo.profile.line-between`): the samples the chart drew, so a leg
/// emphasised on a map is the leg stated in the row beside it.
///
/// The stretch is held to the samples, so one past them stops at the first or
/// the last. The line starts where the stretch starts and ends where it ends,
/// each read on the line between the two samples either side of it, the short
/// way round across the antimeridian with its longitude brought within
/// [-180, 180], and holds every sample strictly between the two; so a stretch
/// shorter than the gap between two samples is still a line. Where two lines
/// meet at one distance, a stretch starting there starts on the later line
/// and one ending there ends on the earlier. `null` where the stretch holds no
/// length of the curve: given backwards, of no length or wholly past the
/// samples, and for an empty series.
GeoJsonLineString? lineBetween(
  List<ElevationPoint> points,
  double from,
  double to,
) {
  if (points.isEmpty) return null;
  final low = math.max(from, points.first.distance);
  final high = math.min(to, points.last.distance);
  if (!(high > low)) return null;
  final setsOutFrom = startIndexAt(points, low);
  final start = setsOutFrom >= 0
      ? _place(points[setsOutFrom].lngLat)
      : positionAt(points, low);
  final end = positionAt(points, high);
  if (start == null || end == null) return null;
  final coordinates = <List<double>>[start];
  var index = firstIndexAtOrPast(points, low);
  while (index < points.length && points[index].distance < high) {
    if (points[index].distance > low) {
      coordinates.add(_place(points[index].lngLat));
    }
    index += 1;
  }
  coordinates.add(end);
  return GeoJsonLineString(coordinates);
}

/// Where the curve of [points] stands on the ground [distance] meters from the
/// itinerary's start, `[longitude, latitude]`, read on the line between the two
/// samples either side of it as `elevationAt` reads the altitude there, the
/// short way round across the antimeridian, its longitude brought within
/// [-180, 180].
///
/// `null` for no sample, and for a distance that is not a number.
List<double>? positionAt(List<ElevationPoint> points, double distance) {
  if (points.isEmpty || distance.isNaN) return null;
  final first = points.first;
  final last = points.last;
  if (distance <= first.distance) return _place(first.lngLat);
  if (distance >= last.distance) return _place(last.lngLat);
  final index = firstIndexAtOrPast(points, distance);
  if (index <= 0 || index >= points.length) return null;
  final after = points[index];
  final before = points[index - 1];
  if (after.distance == distance) return _place(after.lngLat);
  final run = after.distance - before.distance;
  final ratio = run > 0 ? (distance - before.distance) / run : 0.0;
  if (ratio == 0) return _place(before.lngLat);
  return [
    wrapLongitudePastRange(
      before.lngLat[0] +
          longitudeDelta(before.lngLat[0], after.lngLat[0]) * ratio,
    ),
    before.lngLat[1] + (after.lngLat[1] - before.lngLat[1]) * ratio,
  ];
}

/// The longitude and latitude of [lngLat], its altitude left out.
List<double> _place(List<double> lngLat) => lngLat.take(2).toList();
