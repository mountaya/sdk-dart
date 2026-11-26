import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/segment_row_target.dart';
import '../rules/waypoint_row_target.dart';
import 'map_target.dart';

/// What the data elements draw of one itinerary, read once from its answer: the geometry its
/// curve walks, the series, the figures stated over those derived, the legs as rows, and the
/// places as profile places and as rows.
///
/// A chain the app states, `legs`, is also the curve: its legs' geometries are walked in place of
/// the itinerary's, which a chain carrying none falls back to, so a chip never describes a line it
/// was not cut from.
final class ItineraryDrawing {
  /// The drawing of [resolved], `null` while there is none, walked along [legs] where the app
  /// states a chain.
  factory ItineraryDrawing(
    ResolvedItinerary? resolved, [
    List<ItineraryLeg>? legs,
  ]) {
    final geometry =
        (legs == null ? null : chainGeometry(legs)) ?? resolved?.geometry;
    final series = buildElevationSeries(geometry);
    return ItineraryDrawing._(
      resolved: resolved,
      legs: legs,
      geometry: geometry,
      series: series,
      characteristics: resolveCharacteristics(
        profileTotals(series),
        resolved?.characteristics,
      ),
      rows: itinerarySegmentRows(series, legs ?? resolved?.legs ?? const []),
      places: [
        for (final place in resolved?.waypoints ?? const <ItineraryPlace>[])
          ProfilePlace.of(place),
      ],
    );
  }

  ItineraryDrawing._({
    required this.resolved,
    required this.legs,
    required this.geometry,
    required this.series,
    required this.characteristics,
    required this.rows,
    required this.places,
  });

  /// The itinerary drawn, `null` while there is none.
  final ResolvedItinerary? resolved;

  /// The chain the app states, `null` for the itinerary's own.
  final List<ItineraryLeg>? legs;

  /// The geometry the curve walks.
  final GeoJsonGeometry? geometry;

  /// The itinerary read for its profile.
  final ElevationSeries series;

  /// The itinerary's figures, the server's over the ones the geometry reads.
  final ResolvedCharacteristics characteristics;

  /// The itinerary's legs as table rows.
  final List<ItinerarySegmentRow> rows;

  /// The itinerary's places, as a profile marks them.
  final List<ProfilePlace> places;

  /// The itinerary's places as its waypoint table's rows.
  late final List<ItineraryWaypointRow> waypointRows = itineraryWaypointRows(
    series,
    geometry,
    places,
  );

  /// The window of the whole itinerary.
  ProfileRange get whole => ProfileRange(from: 0, to: series.totalDistance);

  /// Whether this drawing is of [resolved] along [legs], so an element draws it again only where
  /// either changed.
  bool isOf(ResolvedItinerary? resolved, List<ItineraryLeg>? legs) =>
      identical(this.resolved, resolved) && identical(this.legs, legs);

  /// What a profile's cursor on sample [index] writes to a map: the marker at the sample, and the
  /// leg under it lit, the later of two at the meter they share; nothing where no sample stands at
  /// [index].
  MapTarget cursorTarget(int? index) {
    final points = series.points;
    if (index == null || index < 0 || index >= points.length) {
      return const MapTarget();
    }
    final point = points[index];
    final row = rowAt(rows, point.distance);
    return MapTarget(
      lngLat: point.lngLat,
      stretch: row == null ? null : lineBetween(points, row.from, row.to),
      stretchKey: row?.key,
    );
  }

  /// What pointing a segment table's [row] writes to a map: the marker at the sample nearest the
  /// leg's end, the place a roadbook's row is about arriving at, and the leg lit as its stretch of
  /// the series, so a row standing for several legs lights them all (`segmentRowTarget`).
  MapTarget segmentTarget(ItinerarySegmentRow? row) =>
      segmentRowTarget(series, row);

  /// What pointing a waypoint table's [row] writes to a map: the marker at the sample nearest the
  /// place's pass, the row being the place itself, and no stretch lit (`waypointRowTarget`).
  MapTarget waypointTarget(ItineraryWaypointRow? row) =>
      waypointRowTarget(series, row);
}
