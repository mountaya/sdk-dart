import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

double? _numberOrNull(Object? json) => json == null ? null : _number(json);

int _integer(Object? json) => switch (json) {
  final int value => value,
  final double value when value == value.roundToDouble() => value.toInt(),
  _ => fail('expected an integer, found $json'),
};

int? _integerOrNull(Object? json) => json == null ? null : _integer(json);

String? _textOrNull(Object? json) => switch (json) {
  null => null,
  final String text => text,
  _ => fail('expected a text or null, found $json'),
};

List<Object?> _list(Object? json) => switch (json) {
  final List<Object?> items => items,
  _ => fail('expected a list, found $json'),
};

Map<String, Object?> _map(Object? json) => switch (json) {
  final Map<String, Object?> members => members,
  _ => fail('expected an object, found $json'),
};

List<double> _position(Object? json) => [
  for (final value in _list(json)) _number(value),
];

List<List<double>> _line(Object? json) => [
  for (final vertex in _list(json)) _position(vertex),
];

/// A step of the navigation vocabulary as the fixtures write one.
NavigationStep _step(Object? json) {
  final step = _map(json);
  return NavigationStep(
    fromIndex: _integer(step['fromIndex']),
    toIndex: _integer(step['toIndex']),
    maneuver: rest_schema.ManeuverType(switch (step['maneuver']) {
      final String maneuver => maneuver,
      final other => fail('a maneuver is a text, not $other'),
    }),
    name: _textOrNull(step['name']),
    distance: _numberOrNull(step['distance']),
    duration: _numberOrNull(step['duration']),
    exitNumber: _integerOrNull(step['exitNumber']),
  );
}

List<NavigationStep> _steps(Object? json) => [
  for (final step in json == null ? const <Object?>[] : _list(json))
    _step(step),
];

/// A step as the fixtures write one, every member stated and null where it
/// holds none.
Map<String, Object?> _written(NavigationStep step) => {
  'distance': step.distance,
  'duration': step.duration,
  'exitNumber': step.exitNumber,
  'fromIndex': step.fromIndex,
  'maneuver': step.maneuver.value,
  'name': step.name,
  'toIndex': step.toIndex,
};

/// An itinerary segment as REST answers it, holding the members the case
/// writes, `position`, `geojson`, `steps` and `duration` read by the rule and
/// `id` and `mode`, and a placeholder for every other the type requires:
/// revision 1, created at the epoch by `user`.
rest_schema.ItinerarySegment _restSegment(Object? json) =>
    rest_schema.ItinerarySegment.fromJson({
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'itinerary_id': 'itinerary',
      'name': 'segment',
      'revision': 1,
      ..._map(json),
    });

/// An itinerary waypoint as REST answers it, holding the members the case
/// writes, `position`, `name` and `geojson` read by the rule and `id` and
/// `mode`, and a placeholder for every other the type requires.
rest_schema.ItineraryWaypoint _restWaypoint(Object? json) =>
    rest_schema.ItineraryWaypoint.fromJson({
      'amenities': const <Object?>[],
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'itinerary_id': 'itinerary',
      'revision': 1,
      ..._map(json),
    });

Map<String, Object?> _remainder(NavigationRemainder remainder) => {
  'distance': remainder.distance,
  'duration': remainder.duration,
};

void main() {
  // The case's `steps`, as the `surface` it names sends them, are decoded by
  // the printed type's own decoder, so a maneuver neither spells reaches the
  // adapter as written.
  conformance('geo.navigation.steps', (c) {
    final coordinateCount = _integer(c.inputMap['coordinateCount']);
    final written = c.inputMap['steps'];
    final reading = switch (c.inputMap['surface']) {
      'data' => readDirectionsSteps(
        written == null
            ? null
            : [
                for (final step in _list(written))
                  data_schema.DirectionsStep.fromJson(step),
              ],
        coordinateCount: coordinateCount,
      ),
      'rest' => readItineraryDirectionsSteps(
        written == null
            ? null
            : [
                for (final step in _list(written))
                  rest_schema.ItineraryDirectionsStep.fromJson(step),
              ],
        coordinateCount: coordinateCount,
      ),
      final other => fail('`$other` is no surface'),
    };
    expectAgrees({
      'refused': reading.refused,
      'steps': [for (final step in reading.steps) _written(step)],
    }, c.expect);
  });

  conformance('geo.navigation.stepless-route', (c) {
    final followed = followedRouteOf(
      NavigationRoute(
        line: _line(c.inputMap['line']),
        steps: _steps(c.inputMap['steps']),
        duration: _numberOrNull(c.inputMap['duration']),
      ),
    );
    expectAgrees(
      followed == null
          ? null
          : [for (final step in followed.steps) _written(step)],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  // The case writes a step's `maneuver`, `name` and `exitNumber`, the members
  // an instruction reads, and the runner builds the step on vertex 0 alone,
  // which no instruction reads. The fixture's `keys`, every key with the
  // arguments it takes in order, is held to `NavigationInstructionKey`.
  conformance('geo.navigation.instruction-keys', (c) {
    expectAgrees(
      {
        for (final key in NavigationInstructionKey.values)
          key.id: [for (final argument in key.arguments) argument.id],
      },
      c.fixture.constants?['keys'],
      reason: 'the constant keys',
    );
    final instruction = stepInstruction(
      NavigationStep(
        fromIndex: 0,
        toIndex: 0,
        maneuver: rest_schema.ManeuverType(switch (c.inputMap['maneuver']) {
          final String maneuver => maneuver,
          final other => fail('a maneuver is a text, not $other'),
        }),
        name: _textOrNull(c.inputMap['name']),
        exitNumber: _integerOrNull(c.inputMap['exitNumber']),
      ),
    );
    expectAgrees({
      'arguments': {
        for (final argument in instruction.key.arguments)
          argument.id: switch (argument) {
            NavigationInstructionArgument.exit => instruction.exit,
            NavigationInstructionArgument.name => instruction.name,
          },
      },
      'key': instruction.key.id,
    }, c.expect);
  });

  // The case's steps are the ones the route is followed by, so the route is
  // built through `followedRouteOf`, which keeps steps that tile their line as
  // they are.
  conformance('geo.navigation.progress', (c) {
    final route = followedRouteOf(
      NavigationRoute(
        line: _line(c.inputMap['line']),
        steps: _steps(c.inputMap['steps']),
      ),
    );
    if (route == null) fail('the case\'s line holds no vertex');
    final progress = navigationProgressAt(
      route,
      _position(c.inputMap['position']),
      previous: _number(c.inputMap['previous']),
    );
    expectAgrees(
      {
        'along': progress.along,
        'next': progress.next,
        'step': progress.step,
        'toArrival': _remainder(progress.toArrival),
        'toManeuver': _remainder(progress.toManeuver),
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  // The case's segments and waypoints are built as REST answers them and
  // handed to the published rule, the route answered as the fixture writes
  // one, and the reach a waypoint names a joint at held to the profile's.
  conformance('geo.navigation.itinerary-route', (c) {
    expectAgrees(
      {'proximityMeters': waypointProximityMeters},
      c.fixture.constants,
      reason: 'the constant proximityMeters',
    );
    final route = readItineraryRoute(
      [
        for (final segment in _list(c.inputMap['segments']))
          _restSegment(segment),
      ],
      waypoints: [
        for (final waypoint in _list(c.inputMap['waypoints']))
          _restWaypoint(waypoint),
      ],
    );
    expectAgrees(
      route == null
          ? null
          : {
              'duration': route.duration,
              'line': route.line,
              'steps': [for (final step in route.steps) _written(step)],
            },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  // A case with `meters` holds the threshold to a distance already measured;
  // one with a `line` and a `position` measures the traveller to the route as
  // a corridor is measured. The fixture's threshold is held to
  // `offRouteMeters`.
  conformance('geo.navigation.off-route', (c) {
    expectAgrees(
      offRouteMeters,
      c.fixture.constants?['offRouteMeters'],
      reason: 'the constant offRouteMeters',
    );
    final meters = c.inputMap['meters'];
    final off = meters == null
        ? isOffRouteAt(_position(c.inputMap['position']), [
            GeoJsonLineString(_line(c.inputMap['line'])),
          ])
        : isOffRoute(_number(meters));
    expectAgrees(off, c.expect);
  });
}
