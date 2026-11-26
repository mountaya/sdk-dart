/// What an itinerary's two tables write to the map beside them and light, as
/// a reader points at their rows and the map's own cursor at its legs.
///
/// `map.profile.table-rows` proves segmentRowTarget, waypointRowTarget and
/// isSegmentRowLit, played as the tables play them: each table's MapLink
/// writes the target of the row pointed at to a `MapEngine`, under the
/// table's own cursor marker id.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/map_link.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/is_segment_row_lit.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/segment_row_target.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/waypoint_row_target.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.profile.table-rows', (c) {
    final input = c.inputMap;
    final series = _seriesOf(objectOf(input['series']));
    final segments = [
      for (final (index, written) in listOf(
        input['segments'] ?? const <Object?>[],
      ).indexed)
        () {
          final row = objectOf(written);
          final id = textOf(row['id']);
          return ItinerarySegmentRow(
            key: id,
            id: id,
            name: '',
            index: index,
            from: numberOf(row['from']),
            to: numberOf(row['to']),
            metrics: const ItinerarySegmentRowMetrics(),
            memberIds: textsOf(row['memberIds'] ?? const <Object?>[]),
          );
        }(),
    ];
    final waypoints = [
      for (final (index, written) in listOf(
        input['waypoints'] ?? const <Object?>[],
      ).indexed)
        () {
          final row = objectOf(written);
          final key = textOf(row['key']);
          final at = numberOf(row['at']);
          return ItineraryWaypointRow(
            key: key,
            place: ProfilePlace(
              placement: ProfileWaypointAtDistance(id: key, distance: at),
            ),
            index: index,
            from: at,
            to: at,
            metrics: ItineraryWaypointRowMetrics(distance: at),
          );
        }(),
    ];
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final segmentTable = MapLink(segmentTableCursorMarkerId);
    final waypointTable = MapLink(waypointTableCursorMarkerId);
    String? hovered;
    String? highlighted;
    final answers = <Object?>[];
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      switch (textOf(step['step'])) {
        case 'point' || 'leave':
          final row = step['row'] == null ? null : textOf(step['row']);
          switch (textOf(step['table'])) {
            case 'segments':
              final pointed = row == null
                  ? null
                  : segments.firstWhere(
                      (each) => each.key == row,
                      orElse: () => fail('no segment row `$row`'),
                    );
              if (segmentTable.point(pointed?.key)) {
                segmentTable.write(segmentRowTarget(series, pointed), map, map);
              }
            case 'waypoints':
              final pointed = row == null
                  ? null
                  : waypoints.firstWhere(
                      (each) => each.key == row,
                      orElse: () => fail('no waypoint row `$row`'),
                    );
              if (waypointTable.point(pointed?.key)) {
                waypointTable.write(
                  waypointRowTarget(series, pointed),
                  map,
                  map,
                );
              }
            case final other:
              fail('no table is called `$other`');
          }
        case 'hover':
          hovered = step['segment'] == null ? null : textOf(step['segment']);
        case 'highlight':
          highlighted = textOf(step['row']);
        case final other:
          fail('no step is called `$other`');
      }
      answers.add({
        'emphasis': switch (map.geometry(GeometrySlot.emphasis).geometry) {
          final geometry? => geometry.toJson()['coordinates'],
          null => null,
        },
        'lit': {
          'segments': [
            for (final row in segments)
              if (isSegmentRowLit(
                row,
                pointed: segmentTable.pointed as String?,
                highlighted: highlighted,
                hovered: hovered,
              ))
                row.id,
          ],
          'waypoints': [
            for (final row in waypoints)
              if (waypointTable.pointed == row.key) row.key,
          ],
        },
        'markers': [
          for (final marker in map.state.markers)
            {'id': marker.id, 'lngLat': marker.position},
        ],
      });
    }
    map.close();
    expectAgrees(answers, c.expect, tolerance: c.fixture.tolerance);
  });
}

/// The series the case states, as the profile fixtures write one.
ElevationSeries _seriesOf(Map<String, Object?> written) => ElevationSeries(
  points: [
    for (final written in listOf(written['points']))
      () {
        final point = objectOf(written);
        return ElevationPoint(
          distance: numberOf(point['distance']),
          elevation: numberOf(point['elevation']),
          lngLat: numbersOf(point['lngLat']),
          index: numberOf(point['index']).toInt(),
        );
      }(),
  ],
  totalDistance: numberOf(written['totalDistance']),
  minElevation: numberOf(written['minElevation']),
  maxElevation: numberOf(written['maxElevation']),
);
