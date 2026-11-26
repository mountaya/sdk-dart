/// The navigation capabilities whose rules are internal, `api: false` in the
/// registry: the status table, the route requests, an engine's walk and the
/// prompts an engine that speaks says, which a consumer observes through an
/// engine's state and voice and never names.
///
/// They are run here, apart from `navigation_test.dart`, whose `api: true`
/// runners reach their rules through the barrel alone.
library;

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/navigation/contracts/navigation_event.dart';
import 'package:mountaya_geo/src/navigation/contracts/route_request_event.dart';
import 'package:mountaya_geo/src/navigation/contracts/route_requests.dart';
import 'package:mountaya_geo/src/navigation/rules/navigation_status_after.dart';
import 'package:mountaya_geo/src/navigation/rules/route_requests_after.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

String _text(Object? json) => switch (json) {
  final String text => text,
  _ => fail('expected a text, found $json'),
};

List<Object?> _list(Object? json) => switch (json) {
  final List<Object?> items => items,
  _ => fail('expected a list, found $json'),
};

Map<String, Object?> _map(Object? json) => switch (json) {
  final Map<String, Object?> members => members,
  _ => fail('expected an object, found $json'),
};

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

List<double> _position(Object? json) => [
  for (final value in _list(json)) _number(value),
];

/// A route as the navigation fixtures write one: its `line`, its `steps` as
/// `geo.navigation.progress` writes them, and its `duration` where it states
/// one.
NavigationRoute _route(Map<String, Object?> json) => NavigationRoute(
  line: [for (final vertex in _list(json['line'])) _position(vertex)],
  steps: [
    for (final item
        in json['steps'] == null ? const <Object?>[] : _list(json['steps']))
      _step(_map(item)),
  ],
  duration: _numberOrNull(json['duration']),
);

NavigationStep _step(Map<String, Object?> step) => NavigationStep(
  fromIndex: _integer(step['fromIndex']),
  toIndex: _integer(step['toIndex']),
  maneuver: rest_schema.ManeuverType(_text(step['maneuver'])),
  name: _textOrNull(step['name']),
  distance: _numberOrNull(step['distance']),
  duration: _numberOrNull(step['duration']),
  exitNumber: _integerOrNull(step['exitNumber']),
);

/// The route a case states, followed as every engine follows one, through
/// `followedRouteOf`.
FollowedRoute _followed(Map<String, Object?> json) =>
    switch (followedRouteOf(_route(json))) {
      final followed? => followed,
      null => fail('the case\'s line holds no vertex'),
    };

/// A progress as `geo.navigation.progress` writes one.
NavigationProgress _progress(Map<String, Object?> json) {
  NavigationRemainder remainder(Object? written) {
    final members = _map(written);
    return NavigationRemainder(
      distance: _number(members['distance']),
      duration: _numberOrNull(members['duration']),
    );
  }

  return NavigationProgress(
    along: _number(json['along']),
    step: _integer(json['step']),
    next: _integerOrNull(json['next']),
    toManeuver: remainder(json['toManeuver']),
    toArrival: remainder(json['toArrival']),
  );
}

/// [progress] as `geo.navigation.progress` writes it.
Map<String, Object?> _writtenProgress(NavigationProgress progress) => {
  'along': progress.along,
  'next': progress.next,
  'step': progress.step,
  'toArrival': {
    'distance': progress.toArrival.distance,
    'duration': progress.toArrival.duration,
  },
  'toManeuver': {
    'distance': progress.toManeuver.distance,
    'duration': progress.toManeuver.duration,
  },
};

/// [instruction] as `geo.navigation.instruction-keys` writes one: its key,
/// and each argument its key takes.
Map<String, Object?> _writtenInstruction(NavigationInstruction instruction) => {
  'arguments': {
    for (final argument in instruction.key.arguments)
      argument.id: switch (argument) {
        NavigationInstructionArgument.exit => instruction.exit,
        NavigationInstructionArgument.name => instruction.name,
      },
  },
  'key': instruction.key.id,
};

void main() {
  // The fixture's two closed sets are held to `NavigationStatus` and
  // `NavigationEvent` in order, its initial status to the status of
  // `NavigationState.idle`, and its table, cell by cell, to
  // `navigationStatusAfter`.
  conformance('geo.navigation.status', (c) {
    final constants = c.fixture.constants;
    expectAgrees(
      [for (final event in NavigationEvent.values) event.id],
      constants?['events'],
      reason: 'the constant events',
    );
    expectAgrees(
      NavigationState.idle.status.id,
      constants?['initial'],
      reason: 'the constant initial',
    );
    expectAgrees(
      [for (final status in NavigationStatus.values) status.id],
      constants?['statuses'],
      reason: 'the constant statuses',
    );
    expectAgrees(
      {
        for (final status in NavigationStatus.values)
          status.id: {
            for (final event in NavigationEvent.values)
              event.id: navigationStatusAfter(status, event).id,
          },
      },
      constants?['transitions'],
      reason: 'the constant transitions',
    );
    var status = NavigationState.idle.status;
    final after = <String>[];
    for (final id in _list(c.inputMap['events'])) {
      final event = NavigationEvent.values
          .where((event) => event.id == id)
          .firstOrNull;
      if (event == null) fail('`$id` is no event');
      status = navigationStatusAfter(status, event);
      after.add(status.id);
    }
    expectAgrees(after, c.expect);
  });

  // A request is named by the case; an `answer` or a `fail` names the request
  // it answers, which the runner reads as the ticket that request last left
  // under, and a route and a failure are one answer to the rule, told apart
  // only in what is delivered.
  conformance('geo.navigation.route-request', (c) {
    var requests = const RouteRequests<String>.atRest();
    final tickets = <String, int>{};
    final sent = <String>[];
    final delivered = <Map<String, Object?>>[];
    void leave(({String request, int ticket})? send) {
      if (send == null) return;
      tickets[send.request] = send.ticket;
      sent.add(send.request);
    }

    for (final item in _list(c.inputMap['events'])) {
      final event = _map(item);
      switch (_text(event['event'])) {
        case 'request':
          final outcome = routeRequestsAfter(
            requests,
            RouteRequestMade(_text(event['request'])),
          );
          requests = outcome.state;
          leave(outcome.send);
        case final kind when kind == 'answer' || kind == 'fail':
          final request = _text(event['request']);
          final ticket = tickets[request];
          if (ticket == null) fail('`$request` is answered and was never sent');
          final outcome = routeRequestsAfter(
            requests,
            RouteRequestAnswered<String>(ticket),
          );
          requests = outcome.state;
          leave(outcome.send);
          if (outcome.deliver) {
            delivered.add({
              'answer': kind == 'answer' ? 'route' : 'failure',
              'request': request,
            });
          }
        case 'cancel':
          requests = routeRequestsAfter(
            requests,
            const RouteRequestsCancelled<String>(),
          ).state;
        case final other:
          fail('`$other` is no event');
      }
    }
    expectAgrees({'delivered': delivered, 'sent': sent}, c.expect);
  });

  // A plan is written step by step, its length and its prompts, each prompt
  // its id, its instruction as `geo.navigation.instruction-keys` writes one,
  // and its trigger; a due prompt is written by its id. The fixture's two
  // distances are held to `promptMeters` and `promptSlackMeters`.
  conformance('geo.navigation.prompts', (c) {
    final constants = c.fixture.constants;
    expectAgrees(
      promptMeters,
      constants?['promptMeters'],
      reason: 'the constant promptMeters',
    );
    expectAgrees(
      promptSlackMeters,
      constants?['promptSlackMeters'],
      reason: 'the constant promptSlackMeters',
    );
    final input = c.inputMap;
    final plan = guidancePlanOf(_followed(input));
    if (plan == null) fail('the case\'s line names no place');
    switch (_text(input['ask'])) {
      case 'plan':
        expectAgrees(
          [
            for (final step in plan.steps)
              {
                'length': step.meters,
                'prompts': [
                  for (final prompt in step.prompts)
                    {
                      'id': prompt.id,
                      'instruction': _writtenInstruction(prompt.instruction),
                      'trigger': prompt.meters,
                    },
                ],
              },
          ],
          c.expect,
          tolerance: c.fixture.tolerance,
        );
      case 'due':
        final progress = switch (input['progress']) {
          null => null,
          final written => _progress(_map(written)),
        };
        expectAgrees(duePrompt(plan, progress)?.id, c.expect);
      case final other:
        fail('`$other` is no question');
    }
  });

  // The script is played over one `ScriptedNavigationEngine`, whose commands
  // and answers each take effect before they return, so the state read after
  // a step is the one the engine committed last in it. An `answer` or a
  // `fail` answers the latest request sent under the name it gives.
  conformance('geo.navigation.engine-walk', (c) {
    final routes = _map(c.inputMap['routes']);
    final engine = ScriptedNavigationEngine<String>();
    addTearDown(engine.close);
    ScriptedRouteRequest<String> sentUnder(String name) {
      for (final request in engine.sent.reversed) {
        if (request.request == name) return request;
      }
      fail('`$name` is answered and was never sent');
    }

    // A case stating `failures` reads each state's failure by its kind.
    final failures = c.inputMap['failures'] == true;
    final states = <Map<String, Object?>>[];
    for (final item in _list(c.inputMap['steps'])) {
      final step = _map(item);
      var refused = false;
      switch (_text(step['step'])) {
        case 'start':
          engine.start(_text(step['request']));
        case 'reroute':
          engine.reroute(_text(step['request']));
        case 'stop':
          engine.stop();
        case 'answer':
          final name = _text(step['request']);
          sentUnder(name).answer(_route(_map(routes[name])));
        case 'fail':
          final name = _text(step['request']);
          sentUnder(name).fail(StateError('the case fails `$name`'));
        case 'position':
          // A position that names no place is refused as Dart refuses a value
          // a call cannot take, with an `ArgumentError`.
          try {
            engine.setPosition(_position(step['position']));
          } on ArgumentError {
            refused = true;
          }
        case final other:
          fail('`$other` is no step');
      }
      final state = engine.state;
      states.add({
        'progress': switch (state.progress) {
          null => null,
          final progress => _writtenProgress(progress),
        },
        'status': state.status.id,
        if (failures)
          'failure': switch (state.error) {
            null => null,
            RouteFailedNavigationError() => 'route-failed',
            EmptyRouteNavigationError() => 'empty-route',
            final other => fail('no failure kind is $other'),
          },
        if (refused) 'refused': true,
      });
    }
    expectAgrees(
      {
        'sent': [for (final request in engine.sent) request.request],
        'states': states,
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
