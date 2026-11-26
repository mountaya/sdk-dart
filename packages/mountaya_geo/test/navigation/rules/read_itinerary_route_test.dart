import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A segment at [position] of [geojson], with [steps] as REST writes them.
rest_schema.ItinerarySegment _segment(
  int position,
  Object? geojson, {
  List<Map<String, Object?>>? steps,
  double? duration = 600,
}) => rest_schema.ItinerarySegment.fromJson({
  'created_at': '1970-01-01T00:00:00Z',
  'created_by': {'id': 'user'},
  'duration': duration,
  'geojson': geojson,
  'id': 'segment-$position',
  'itinerary_id': 'itinerary',
  'mode': 'directions',
  'name': 'segment',
  'position': position,
  'revision': 1,
  'steps': steps,
});

/// A waypoint at [position] named [name], standing where [geojson] says.
rest_schema.ItineraryWaypoint _waypoint(
  int position,
  String? name,
  Object? geojson,
) => rest_schema.ItineraryWaypoint.fromJson({
  'amenities': const <Object?>[],
  'created_at': '1970-01-01T00:00:00Z',
  'created_by': {'id': 'user'},
  'geojson': geojson,
  'id': 'waypoint-$position',
  'itinerary_id': 'itinerary',
  'mode': 'point',
  'name': name,
  'position': position,
  'revision': 1,
});

Map<String, Object?> _line(List<List<double>> coordinates) => {
  'coordinates': coordinates,
  'type': 'LineString',
};

void main() {
  const first = [
    [6.8652, 45.9237],
    [6.8752, 45.9287],
  ];
  const second = [
    [6.8752, 45.9287],
    [6.8852, 45.9337],
  ];

  test('a line held deeper in a collection is the segment\'s, and a waypoint '
      'in a collection is placed by its first point', () {
    final route = readItineraryRoute(
      [
        _segment(0, {
          'geometries': [
            {
              'coordinates': [
                [6.8652, 45.9237],
              ],
              'type': 'MultiPoint',
            },
            {
              'geometries': [_line(first)],
              'type': 'GeometryCollection',
            },
          ],
          'type': 'GeometryCollection',
        }),
        _segment(1, _line(second)),
      ],
      waypoints: [
        _waypoint(0, 'Lac Blanc', {
          'geometries': [
            {
              'coordinates': [6.8752, 45.9287],
              'type': 'Point',
            },
          ],
          'type': 'GeometryCollection',
        }),
      ],
    );
    if (route == null) fail('two segments holding lines are a route');
    expect(route.line, [...first, second.last]);
    expect(
      [for (final step in route.steps) step.maneuver],
      [
        rest_schema.ManeuverType.depart,
        waypointManeuver,
        rest_schema.ManeuverType.goal,
      ],
    );
    expect(route.steps[1].name, 'Lac Blanc');
    expect(route.steps[1].fromIndex, 1);
    expect(route.steps[1].toIndex, 2);
    expect(route.duration, 1200);
  });

  test('a waypoint whose name is the API\'s word for none names nothing', () {
    final route = readItineraryRoute(
      [_segment(0, _line(first)), _segment(1, _line(second))],
      waypoints: [
        _waypoint(0, '-', {
          'coordinates': [6.8752, 45.9287],
          'type': 'Point',
        }),
        _waypoint(1, '', {
          'coordinates': [6.8752, 45.9287],
          'type': 'Point',
        }),
      ],
    );
    expect(route?.steps[1].maneuver, waypointManeuver);
    expect(route?.steps[1].name, isNull);
  });

  test('a LineString of no vertex holds no line, and passes over its '
      'duration', () {
    final route = readItineraryRoute([
      _segment(0, _line(first)),
      _segment(1, _line(const []), duration: null),
      _segment(2, _line(second)),
    ], waypoints: const []);
    expect(route?.duration, 1200);
    expect(route?.line, hasLength(3));
    expect(
      readItineraryRoute([_segment(0, _line(const []))], waypoints: const []),
      isNull,
    );
  });

  test('the instruction of a waypoint step is the waypoint\'s', () {
    final route = readItineraryRoute(
      [_segment(0, _line(first)), _segment(1, _line(second))],
      waypoints: [
        _waypoint(0, 'Lac Blanc', {
          'coordinates': [6.8752, 45.9287],
          'type': 'Point',
        }),
      ],
    );
    if (route == null) fail('two segments holding lines are a route');
    final instruction = stepInstruction(route.steps[1]);
    expect(instruction.key, NavigationInstructionKey.waypoint);
    expect(instruction.name, 'Lac Blanc');
  });
}
