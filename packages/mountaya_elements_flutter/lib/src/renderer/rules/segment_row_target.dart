import 'package:mountaya_geo/mountaya_geo.dart';

import '../contracts/map_target.dart';

/// What pointing a segment table's [row] of an itinerary read as [series] writes to a map
/// (`map.profile.table-rows`): the marker at the sample nearest the leg's end, the earlier of two
/// as near, the place a roadbook's row is about arriving at, and the leg lit as its stretch of the
/// series, so a row standing for several legs lights them all; nothing where [row] is `null`.
MapTarget segmentRowTarget(ElevationSeries series, ItinerarySegmentRow? row) {
  if (row == null) return const MapTarget();
  final points = series.points;
  return MapTarget(
    lngLat: switch (nearestSampleIndex(points, row.to)) {
      final int index => points[index].lngLat,
      null => null,
    },
    stretch: lineBetween(points, row.from, row.to),
    stretchKey: row.key,
  );
}
