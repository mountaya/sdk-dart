import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/elevation_series.dart';
import '../contracts/itinerary_segment_row_metrics.dart';
import '../contracts/itinerary_waypoint_row.dart';
import '../contracts/itinerary_waypoint_row_metrics.dart';
import '../contracts/profile_place.dart';
import 'elevation_at.dart';
import 'range_totals.dart';
import 'resolve_waypoints.dart';

/// An itinerary's [places] as its waypoint rows, one per pass of a place in
/// itinerary order (`geo.profile.waypoint-rows`), each placed on [geometry] as
/// `resolveWaypoints` places it, so a loop passing a place twice lists it
/// twice and a loop's start and finish stand at zero and at the total with no
/// radius to tune.
///
/// Each row is reached from the row before, the first from the itinerary's
/// start: its `from` is where the row before stands and its `to` where its
/// place stands. Its altitude is the curve's at its distance, read on the line
/// between the two samples either side; its section figures and its running
/// climb and loss are read off the one cumulative scan of the whole [series]
/// (`rangeTotals`), so the last row's running climb is the itinerary's.
///
/// A place that divides the itinerary states its `metrics` over the derived
/// figures, field by field, on its primary pass alone, the one the order its
/// places are listed in gives it, so an official running figure resets the
/// totals once. From the first row that states one, each running total is the
/// row before's plus this row's section, a stated running figure replacing
/// it; the rows before read the scan digit for digit. Every placed pass is a
/// row, dividing or not.
List<ItineraryWaypointRow> itineraryWaypointRows(
  ElevationSeries series,
  GeoJsonGeometry? geometry,
  List<ProfilePlace> places,
) {
  var previous = 0.0;
  double? runningAscent;
  double? runningDescent;
  var runningDistance = 0.0;
  var follows = false;
  final passes = waypointPasses(geometry, [
    for (final place in places) place.placement,
  ]);
  final rows = <ItineraryWaypointRow>[];
  for (final pass in passes) {
    final place = places[pass.listed];
    final to = pass.distance;
    final from = previous;
    previous = to;
    final reaching = rangeTotals(series, from, to);
    final fromStart = rangeTotals(series, 0, to);
    final stated = pass.isPrimary && place.dividesRoute ? place.metrics : null;
    follows = follows || _statesRowFigure(stated);

    final sectionDistance = stated?.sectionDistance ?? reaching.distance;
    final sectionAscent = stated?.sectionAscent ?? reaching.ascent;
    final sectionDescent = stated?.sectionDescent ?? reaching.descent;
    if (follows) {
      runningAscent = stated?.ascent ?? _carried(runningAscent, sectionAscent);
      runningDescent =
          stated?.descent ?? _carried(runningDescent, sectionDescent);
      runningDistance = stated?.distance ?? (runningDistance + sectionDistance);
    } else {
      runningAscent = fromStart.ascent;
      runningDescent = fromStart.descent;
      runningDistance = to;
    }
    rows.add(
      ItineraryWaypointRow(
        key: pass.key,
        place: place,
        index: rows.length,
        from: from,
        to: to,
        metrics: ItineraryWaypointRowMetrics(
          distance: runningDistance,
          sectionDistance: sectionDistance,
          ascent: runningAscent,
          descent: runningDescent,
          sectionAscent: sectionAscent,
          sectionDescent: sectionDescent,
          altitude: elevationAt(series.points, to),
        ),
      ),
    );
  }
  return rows;
}

/// Whether [stated] holds a figure a waypoint row has a cell for: a section's
/// distance, climb or loss, or a running one.
bool _statesRowFigure(ItinerarySegmentRowMetrics? stated) =>
    stated != null &&
    [
      stated.ascent,
      stated.descent,
      stated.distance,
      stated.sectionAscent,
      stated.sectionDescent,
      stated.sectionDistance,
    ].any((figure) => figure != null);

/// A running [total] with a [section]'s figure added, an absent figure
/// leaving it as it is.
double? _carried(double? total, double? section) =>
    section == null ? total : (total ?? 0) + section;
