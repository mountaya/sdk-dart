import 'dart:math' as math;

import 'package:mountaya_client/mountaya_client.dart';

import '../../geodesy/rules/haversine_meters.dart';
import '../contracts/elevation_point.dart';
import '../contracts/elevation_series.dart';
import 'walk_line.dart';

/// How many samples an elevation series holds where its caller names no other
/// ceiling, the `maxPoints` `geo/elevation-series.json` declares.
///
/// A chart a few hundred pixels wide shows no more, and the thinning is a
/// uniform stride that changes the curve's resolution and not its shape.
const int maxProfilePoints = 500;

/// [geometry] projected onto an elevation series: the great-circle distance
/// along it, in meters, against the altitude its vertices carry, their third
/// value (`geo.profile.elevation-series`).
///
/// Every line the geometry holds is walked in the order it writes them and
/// laid end to end on one distance axis: a LineString is one line, each line
/// of a MultiLineString one, a GeometryCollection holds the lines of what it
/// holds, and anything else, a directions segment's vias included, is none.
/// The jump between two lines costs no distance, since it is a seam in the
/// storage and not ground anyone covers. A vertex with no finite altitude
/// advances the distance and is no sample, so a hole in the terrain data is
/// bridged by the curve; a vertex that names no place is no sample and charges
/// no distance, the line measured across it. No geometry is an itinerary of no
/// length.
///
/// A series of more than [maxPoints] samples is thinned by a uniform stride,
/// keeping the first and the last: slot `k` of the others keeps the sample
/// nearest `k * (count - 1) / (maxPoints - 1)`, the later of two where it
/// stands halfway between them, a half rounding up exactly as the rational
/// reads. A ceiling under two keeps every sample, since a curve needs both its
/// ends. The altitude range and the total distance stay the whole line's.
ElevationSeries buildElevationSeries(
  GeoJsonGeometry? geometry, {
  int maxPoints = maxProfilePoints,
}) {
  final samples = <ElevationPoint>[];
  var distance = 0.0;
  double? minElevation;
  double? maxElevation;
  for (final line in linesOf(geometry)) {
    distance = walkLine(line, distance, haversineMeters, (at, vertex, _) {
      if (vertex == null || vertex.length < 3) return;
      final elevation = vertex[2];
      if (!elevation.isFinite) return;
      samples.add(
        ElevationPoint(
          distance: at,
          elevation: elevation,
          lngLat: List.unmodifiable([vertex[0], vertex[1]]),
          index: samples.length,
        ),
      );
      final lowest = minElevation;
      final highest = maxElevation;
      minElevation = lowest == null ? elevation : math.min(lowest, elevation);
      maxElevation = highest == null ? elevation : math.max(highest, elevation);
    });
  }
  return ElevationSeries(
    points: List.unmodifiable(_downsampled(samples, maxPoints)),
    totalDistance: distance,
    minElevation: minElevation,
    maxElevation: maxElevation,
  );
}

/// [points] thinned to [maxPoints] samples at most by a uniform stride, each
/// renumbered by its place in the answer.
///
/// The first and the last are always kept: slot `k` of the others keeps the
/// sample nearest `k * (count - 1) / (maxPoints - 1)`, the later of two where
/// the slot stands halfway between them. The slot is computed in whole
/// numbers, so a half is a half: a stride in floating point reads
/// 249 * 503 / 498, which is 251.5, as 251.49999999999997. A ceiling under
/// two, or a series already within it, keeps every sample.
List<ElevationPoint> _downsampled(List<ElevationPoint> points, int maxPoints) {
  if (maxPoints < 2 || points.length <= maxPoints) {
    return [for (var i = 0; i < points.length; i++) _renumbered(i, points[i])];
  }
  final last = points.length - 1;
  final slots = maxPoints - 1;
  final kept = <ElevationPoint>[];
  for (var slot = 0; slot < slots; slot++) {
    // The nearest whole index to slot * last / slots, a half up:
    // floor((2 * slot * last + slots) / (2 * slots)).
    final index = (2 * slot * last + slots) ~/ (2 * slots);
    kept.add(_renumbered(kept.length, points[index]));
  }
  kept.add(_renumbered(kept.length, points.last));
  return kept;
}

/// The sample [point] numbered [index].
ElevationPoint _renumbered(int index, ElevationPoint point) {
  if (point.index == index) return point;
  return ElevationPoint(
    distance: point.distance,
    elevation: point.elevation,
    lngLat: point.lngLat,
    index: index,
  );
}
