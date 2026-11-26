import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import '../../geodesy/rules/haversine_meters.dart';
import '../contracts/info_band.dart';
import '../contracts/info_range.dart';
import 'walk_line.dart';

/// The meters in a kilometer.
const double _metersPerKilometer = 1000;

/// The analysis entries [ranges] reads off each of [segments], in chain
/// order, placed on the itinerary's distance axis in kilometers, so each band
/// stands under the points it colours (`geo.profile.info-bands`).
///
/// The segments are the API's, each walked along its `geojson`, and [ranges]
/// picks one analysis off each, as
/// `(segment) => [for (final entry in segment.surface_info ?? []) ...]` does;
/// `null` reads as none. Each segment's lines are laid end to end and walked as
/// the elevation series walks them: distance accumulates within a line, the
/// jump to the next line or the next segment costs none, and a vertex that
/// names no place keeps its index and stands at the distance of the last
/// vertex that did. An index resolves to the distance at that vertex, one past
/// the line to its last vertex and one under zero to its first. A band of no
/// length is dropped, and a band that carries its predecessor's value and
/// starts where it ends or before is merged into it. Every segment advances
/// the axis by the length of its lines, whether or not it yields a band, and
/// one with fewer than two vertices yields none. Values are compared as every
/// Geo value is, by [geoEquals], so two slopes that are no number are one value
/// and merge, and a slope of 0 and one of -0 are two.
List<InfoBand<T>> buildInfoBands<T>(
  List<rest_schema.ItinerarySegment> segments, {
  required List<InfoRange<T>>? Function(rest_schema.ItinerarySegment segment)
  ranges,
}) {
  final bands = <InfoBand<T>>[];
  var itineraryKm = 0.0;
  for (final segment in segments) {
    // The distance at each vertex of the segment's lines laid end to end, the
    // array its indexes address.
    final vertexKm = <double>[];
    var segmentKm = 0.0;
    for (final line in linesOf(segment.geojson)) {
      segmentKm = walkLine(
        line,
        segmentKm,
        _haversineKilometers,
        (km, _, _) => vertexKm.add(km),
      );
    }
    final lastIndex = vertexKm.length - 1;
    if (lastIndex >= 1) {
      for (final range in ranges(segment) ?? <InfoRange<T>>[]) {
        final startKm =
            itineraryKm + vertexKm[range.fromIndex.clamp(0, lastIndex)];
        final endKm = itineraryKm + vertexKm[range.toIndex.clamp(0, lastIndex)];
        if (!(endKm - startKm > 0)) continue;
        if (bands.isNotEmpty) {
          final previous = bands.last;
          if (geoEquals(previous.value, range.value) &&
              previous.endKm >= startKm) {
            bands[bands.length - 1] = InfoBand(
              startKm: previous.startKm,
              endKm: endKm,
              value: previous.value,
            );
            continue;
          }
        }
        bands.add(InfoBand(startKm: startKm, endKm: endKm, value: range.value));
      }
    }
    itineraryKm += segmentKm;
  }
  return bands;
}

/// The great-circle distance between two positions, in kilometers.
double _haversineKilometers(List<double> from, List<double> to) =>
    haversineMeters(from, to) / _metersPerKilometer;
