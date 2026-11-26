import 'package:mountaya_client/mountaya_client.dart';

import '../../geodesy/rules/haversine_meters.dart';
import 'walk_line.dart';

/// The length of [geometry] as an elevation series walks it, and nothing
/// else (`geo.profile.segment-rows`): distance accumulates within each line,
/// the jump from one line's end to the next line's start costs none, and a
/// vertex that names no place is measured across.
///
/// So a leg's span on its itinerary's axis is computable from the leg's own
/// geometry alone, and is the stretch the series built from the whole chain
/// draws it on. No geometry has no length.
double profileLength(GeoJsonGeometry? geometry) {
  var distance = 0.0;
  for (final line in linesOf(geometry)) {
    distance = walkLine(line, distance, haversineMeters);
  }
  return distance;
}
