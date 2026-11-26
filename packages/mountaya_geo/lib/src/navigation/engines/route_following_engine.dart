import 'dart:async';
import 'dart:collection';

import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart';

import '../../camera/rules/names_place.dart';
import '../contracts/navigation_engine.dart';
import '../contracts/navigation_error.dart';
import '../contracts/navigation_event.dart';
import '../contracts/navigation_route.dart';
import '../contracts/navigation_route_source.dart';
import '../contracts/navigation_state.dart';
import '../contracts/route_request_event.dart';
import '../contracts/route_requests.dart';
import '../rules/followed_route_of.dart';
import '../rules/is_off_route.dart';
import '../rules/navigation_progress_at.dart';
import '../rules/navigation_status_after.dart';
import '../rules/route_requests_after.dart';

/// The whole of following a route over the contract's rules: the route
/// requests, the status, the progress and the arrival, and the state a
/// renderer draws.
///
/// Every engine is this machine with a way to get a route and a position: a
/// Dart server, a test or an app with its own location stack hands it
/// positions through [setPosition], `DeviceNavigationEngine` is it with the
/// device beside it, and `ScriptedNavigationEngine` is it with route requests
/// a test answers. Every decision it makes is a rule of the contract's, read
/// where it is stated: which request is sent and which answer is acted on
/// (`geo.navigation.route-request`), the status each event moves it to
/// (`geo.navigation.status`), the steps a route is followed by
/// (`followedRouteOf`), where the traveller stands and what is left
/// (`navigationProgressAt`), and whether they are off the route
/// (`isOffRouteAt`), the last two read in one pass over the route at each
/// position. It holds the state those rules are handed and nothing they do
/// not decide.
///
/// Three edges the contract leaves open are answered as the native SDKs
/// answer them: the arrival is raised where a position read on the route
/// leaves its progress at the end, so a traveller who stops short never
/// arrives; progress is read on every position while a route is held, off the
/// route and while a new route is awaited included; and a new route is asked
/// for by [reroute] alone, never retried.
///
/// ```dart
/// final navigation = RouteFollowingEngine<DirectionsInput>(
///   route: (input, signal) => yourRouteSource(input, signal),
/// );
/// navigation.start(input);
/// navigation.setPosition([6.8655, 45.9239]);
/// ```
///
/// It reads no clock: a position is judged by where it is. Each command has
/// its effect before it returns, and a route request's answer is acted on in a
/// later microtask, never inside the command that sent it, a source that
/// throws at once included, in the zone that command ran in. An engine built
/// over it that must act on each state before any listener sees it is told
/// each one by `onChanged`, inline. The engine is closed by whoever
/// constructed it, and it closes no seam it was handed.
final class RouteFollowingEngine<Request> implements NavigationEngine<Request> {
  /// An engine that is idle, and asks [route] for each route it follows, one
  /// request at a time, each handed an `AbortSignal` that a stop or a close
  /// aborts, so the host's call ends with it and its answer is dropped.
  ///
  /// [onChanged], where given, is told each state that differs from the one
  /// before it, inline and in order, before [subscribe]'s stream is: a route that lands
  /// as much as a command's state. It is for an engine built over this one
  /// that keeps something of its own to each state, as a device engine keeps
  /// its guidance and its location source to the route followed. [state]
  /// already holds the state it is told. A command it makes on this engine has
  /// its effect at once, and its state is handed on after the one it was told,
  /// to [onChanged] and then to [subscribe]'s stream. A request is asked for before the
  /// state that asks for it is committed, and leaves once that state was
  /// handed on, within the command, so a stop or a close it makes on
  /// `routing` or `rerouting` abandons the request before it leaves, and
  /// [route] is never called with it. What it throws passes through the
  /// command that committed the state, or, for a route that landed, to the
  /// zone the request was sent in; the states committed after it reach
  /// [subscribe]'s stream untold, and the request a state asked for leaves all the same.
  RouteFollowingEngine({
    required NavigationRouteSource<Request> route,
    void Function(NavigationState state)? onChanged,
  }) : _source = route,
       _scriptedSend = null,
       _scriptedAbandon = null,
       _onChanged = onChanged;

  /// A machine that sends each request through [send], abandons one through
  /// [abandon], and tells [onChanged] each state it commits: the scripted
  /// engine's wiring, which hands each request to a test, whose answer comes
  /// back through [deliverRoute] or [deliverFailure].
  @internal
  RouteFollowingEngine.scripted({
    required void Function(Request request, int ticket) send,
    required void Function(int ticket) abandon,
    void Function(NavigationState state)? onChanged,
  }) : _source = null,
       _scriptedSend = send,
       _scriptedAbandon = abandon,
       _onChanged = onChanged;

  final NavigationRouteSource<Request>? _source;
  final void Function(Request request, int ticket)? _scriptedSend;
  final void Function(int ticket)? _scriptedAbandon;
  final void Function(NavigationState state)? _onChanged;

  final StreamController<NavigationState> _states =
      StreamController<NavigationState>.broadcast();

  /// The signal handed with each request in flight to the route source, by
  /// its ticket.
  final Map<int, AbortSignal> _flights = {};

  /// The state the machine committed last, which every command reads.
  NavigationState _held = NavigationState.idle;

  /// Every state committed and not yet handed on, in order, each with the
  /// request the command that committed it asked for, which leaves once the
  /// state was handed on: a command `onChanged` makes commits while a state
  /// is being handed on, and its state is handed on after it.
  final Queue<_Committed<Request>> _pending = Queue<_Committed<Request>>();
  bool _handing = false;

  /// The route requests, as `routeRequestsAfter` leaves them.
  RouteRequests<Request> _requests = RouteRequests<Request>.atRest();

  /// The ticket of the request a command asked for and has not sent yet,
  /// which leaves once the state that asked for it was handed on, or `null`
  /// where none waits to leave.
  int? _unsent;

  /// The last position the host stated, read again against a route that
  /// lands after it.
  List<double>? _position;

  bool _closed = false;

  @override
  NavigationState get state => _held;

  @override
  Stream<NavigationState> subscribe() =>
      _closed ? Stream<NavigationState>.value(_held) : _states.stream;

  @override
  void start(Request request) {
    if (_closed) return;
    // Asked before the state is committed, and sent once that state was
    // handed on, so a stop or a close `onChanged` makes on it abandons this
    // request before the route source is called with it.
    final leaving = _ask(request);
    _commit(
      NavigationState(
        status: navigationStatusAfter(_held.status, NavigationEvent.start),
      ),
      leaving: leaving,
    );
  }

  @override
  void reroute(Request request) {
    if (_closed) return;
    final now = _held;
    final rerouting = navigationStatusAfter(
      now.status,
      NavigationEvent.reroute,
    );
    // The table moves the status only off the route, which is the one place
    // a request is owed.
    if (rerouting == now.status) return;
    // Asked and sent as a start's request is.
    final leaving = _ask(request);
    _commit(
      NavigationState(
        status: rerouting,
        route: now.route,
        progress: now.progress,
        error: now.error,
      ),
      leaving: leaving,
    );
  }

  @override
  void setPosition(List<double> position) {
    if (_closed) return;
    if (!namesPlace(position)) {
      throw ArgumentError.value(
        position,
        'position',
        'names no place: pass a [longitude, latitude] of two finite numbers, '
            'in degrees',
      );
    }
    // A copy of the two coordinates alone, so a host that reuses one list for
    // every fix moves nothing held here, and an altitude is never read.
    final stated = <double>[position[0], position[1]];
    _position = stated;
    _read(stated);
  }

  @override
  void stop() {
    if (_closed) return;
    _cancel();
    _commit(
      NavigationState(
        status: navigationStatusAfter(_held.status, NavigationEvent.stop),
      ),
    );
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _cancel();
    // A state committed and not yet handed on, by a close `onChanged` makes,
    // is reported to no listener.
    _pending.clear();
    unawaited(_states.close());
  }

  /// Acts on [route], the answer to the request sent under [ticket], where
  /// the route requests deliver it, and sends what they say to send in its
  /// place.
  @internal
  void deliverRoute(int ticket, NavigationRoute route) =>
      _answered(ticket, () => _receive(route));

  /// Acts on [cause], the failure of the request sent under [ticket] thrown
  /// at [stackTrace], where the route requests deliver it, and sends what
  /// they say to send in its place.
  @internal
  void deliverFailure(int ticket, Object cause, [StackTrace? stackTrace]) =>
      _answered(
        ticket,
        () => _fail(RouteFailedNavigationError(cause, stackTrace: stackTrace)),
      );

  void _answered(int ticket, void Function() act) {
    if (_closed) return;
    final outcome = routeRequestsAfter(
      _requests,
      RouteRequestAnswered<Request>(ticket),
    );
    _requests = outcome.state;
    if (outcome.send case (request: final waiting, ticket: final next)) {
      _send(waiting, next);
      return;
    }
    if (outcome.deliver) act();
  }

  /// Drops the waiting request and abandons the one in flight, which a
  /// request that has not left yet is not: it never leaves.
  void _cancel() {
    final inFlight = _requests.inFlight;
    _requests = routeRequestsAfter(
      _requests,
      RouteRequestsCancelled<Request>(),
    ).state;
    final left = inFlight != _unsent;
    _unsent = null;
    if (inFlight != null && left) _abandon(inFlight);
  }

  /// Tells the route requests a request was made, and answers the one they
  /// say to send, which the command hands to [_commit] to leave once its
  /// state was handed on.
  _Leaving<Request>? _ask(Request request) {
    final outcome = routeRequestsAfter(
      _requests,
      RouteRequestMade<Request>(request),
    );
    _requests = outcome.state;
    final leaving = outcome.send;
    if (leaving != null) _unsent = leaving.ticket;
    return leaving;
  }

  /// Sends [leaving], the request a command asked for, where it still waits
  /// to leave: a stop or a close made while the command's state was handed on
  /// abandoned it, and it never leaves.
  void _leave(_Leaving<Request>? leaving) {
    if (leaving == null || _closed || _unsent != leaving.ticket) return;
    _unsent = null;
    _send(leaving.request, leaving.ticket);
  }

  /// Sends [request] under [ticket]: to the test that answers it, or to the
  /// route source with a signal of its own.
  void _send(Request request, int ticket) {
    final source = _source;
    if (source == null) {
      _scriptedSend?.call(request, ticket);
      return;
    }
    final signal = AbortSignal();
    _flights[ticket] = signal;
    unawaited(_fly(source, request, ticket, signal));
  }

  /// Abandons the request sent under [ticket]: its signal aborts, and its
  /// answer is dropped whatever it is.
  void _abandon(int ticket) {
    _flights.remove(ticket)?.abort();
    _scriptedAbandon?.call(ticket);
  }

  /// Asks [source] for [request], and hands its answer on unless the request
  /// was abandoned meanwhile.
  Future<void> _fly(
    NavigationRouteSource<Request> source,
    Request request,
    int ticket,
    AbortSignal signal,
  ) async {
    NavigationRoute route;
    try {
      // Through `Future.sync`, so a source that throws before it returns a
      // future answers in a later microtask too, after the command that sent
      // the request has committed its state.
      route = await Future.sync(() => source(request, signal));
    } on Object catch (cause, stackTrace) {
      // An abandoned request's answer is dropped whatever it is. A failure the
      // source meets while it is still asked, a timeout of its own, is its
      // failure.
      if (signal.isAborted) return;
      _flights.remove(ticket);
      deliverFailure(ticket, cause, stackTrace);
      return;
    }
    if (signal.isAborted) return;
    _flights.remove(ticket);
    deliverRoute(ticket, route);
  }

  /// Follows a route that landed, where the status table says it was
  /// awaited, and reads the last position against it at once.
  void _receive(NavigationRoute route) {
    final now = _held;
    final navigating = navigationStatusAfter(
      now.status,
      NavigationEvent.routeReceived,
    );
    // An answer the navigation is not awaiting moves nothing.
    if (navigating == now.status) return;
    final followed = followedRouteOf(route);
    if (followed == null) {
      _fail(EmptyRouteNavigationError());
      return;
    }
    _commit(NavigationState(status: navigating, route: followed));
    if (_position case final position?) _read(position);
  }

  /// Records a route request that failed, where the status table says it was
  /// awaited.
  void _fail(NavigationError error) {
    final now = _held;
    final failed = navigationStatusAfter(
      now.status,
      NavigationEvent.routeFailed,
    );
    // An answer the navigation is not awaiting moves nothing.
    if (failed == now.status) return;
    _commit(
      NavigationState(
        status: failed,
        route: now.route,
        progress: now.progress,
        error: error,
      ),
    );
  }

  /// Reads [position] against the route followed, in one pass over its
  /// stretches: the progress from the last one, whether the traveller is off
  /// the route, and, on it, whether their progress stands at its end.
  void _read(List<double> position) {
    final now = _held;
    final route = now.route;
    if (route == null) return;
    final (progress: reading, :metersToRoute) = navigationReadingAt(
      route,
      position,
      previous: now.progress?.along ?? 0,
    );
    final off = isOffRoute(metersToRoute);
    final placed = navigationStatusAfter(
      now.status,
      off ? NavigationEvent.offRoute : NavigationEvent.onRoute,
    );
    final next = !off && reading.toArrival.distance == 0
        ? navigationStatusAfter(placed, NavigationEvent.arrived)
        : placed;
    _commit(
      NavigationState(
        status: next,
        route: route,
        progress: reading,
        error: now.error,
      ),
    );
  }

  /// Commits [next], where it differs from the state held, and hands it on: to
  /// `onChanged`, then to [subscribe]'s stream, each state committed while one
  /// is handed on after it, so both are handed the states in the order they
  /// were committed.
  ///
  /// [leaving], the request the command asked for, leaves once [next] was
  /// handed on.
  void _commit(NavigationState next, {_Leaving<Request>? leaving}) {
    // A close `onChanged` makes ends the command it was told from too: what
    // that command would still commit or send is no state or request of a
    // closed engine.
    if (_closed) return;
    if (next == _held) {
      // Nothing is handed on, so the request leaves at once.
      _leave(leaving);
      return;
    }
    _held = next;
    _pending.addLast((state: next, leaving: leaving));
    if (_handing) return;
    _handing = true;
    try {
      while (_pending.isNotEmpty) {
        final committed = _pending.removeFirst();
        try {
          _onChanged?.call(committed.state);
        } finally {
          // A close `onChanged` makes reports nothing more, the state it was
          // told included.
          if (!_closed) _states.add(committed.state);
          _leave(committed.leaving);
        }
      }
    } finally {
      _handing = false;
      // Where `onChanged` threw, the states committed after it reach the
      // stream untold, and the requests they asked for leave, so a listener
      // still sees every state the machine held and no request is left
      // unsent.
      while (_pending.isNotEmpty) {
        final untold = _pending.removeFirst();
        if (!_closed) _states.add(untold.state);
        _leave(untold.leaving);
      }
    }
  }
}

/// A request the route requests say to send, and the ticket it leaves under.
typedef _Leaving<Request> = ({Request request, int ticket});

/// A state committed and not yet handed on, and the request the command that
/// committed it asked for, which leaves once the state was handed on.
typedef _Committed<Request> = ({
  NavigationState state,
  _Leaving<Request>? leaving,
});
