import 'package:mountaya_geo/mountaya_geo.dart';

import '../contracts/map_target.dart';

/// What pointing a waypoint table's [row] of an itinerary read as [series] writes to a map
/// (`map.profile.table-rows`): the marker at the sample nearest the place's pass, the earlier of
/// two as near, the row being the place itself, and no stretch lit; nothing where [row] is `null`.
MapTarget waypointRowTarget(ElevationSeries series, ItineraryWaypointRow? row) {
  if (row == null) return const MapTarget();
  final points = series.points;
  return MapTarget(
    lngLat: switch (nearestSampleIndex(points, row.to)) {
      final int index => points[index].lngLat,
      null => null,
    },
  );
}
