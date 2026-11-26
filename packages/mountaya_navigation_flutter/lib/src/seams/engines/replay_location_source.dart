import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:mountaya_geo/mountaya_geo.dart'
    show FollowedRoute, positionAtMetersRoute;

import '../contracts/location_source.dart';

/// A location source that walks the route a navigation follows at a steady speed, as a traveller
/// would: a demo, a screen recording, or a test that drives an engine end to end with no device
/// location.
///
/// When a route is followed it states the line's start at once, before [follow] or [start]
/// returns, so a navigation reads its traveller at the start of a route before it reads any
/// position it held from an earlier one: a route followed again after a walk to its end is walked
/// from its start, its departure said, rather than read as arrived. Then, at every `interval`, it
/// states the position `metersPerSecond` times the time walked since the start along the line, as
/// `positionAtMeters` places it, and it ends on the line's last position. The line is measured
/// once, when the route is followed, and each position is found in that measurement rather than in
/// a new one, so a tick costs a search, never a haversine per vertex of the route. Each position is placed
/// by the time walked rather than by a stride added at each tick, so an isolate too busy to tick on
/// time delays a position, never the walk, and a clock read back in time moves the traveller
/// nowhere. A new route is walked from its own start, a navigation that follows none stops the
/// walk, and a speed that is no number above zero, a line of no length, or an interval of none
/// stands at the start. A position the navigation refuses ends the walk.
///
/// It waits with `dart:async`'s [Timer], and reads the time walked from the device's monotonic
/// clock, which no change of the device's time moves, or from `package:clock`'s `clock` where a
/// zone sets one: a test's `fake_async`, where a walk of an hour takes none. It is the one thing
/// of a navigation that waits on time; the engine reads no clock at all.
final class ReplayLocationSource extends LocationSource {
  /// Creates a source that walks each route followed at [metersPerSecond], stating a position at
  /// every [interval].
  ReplayLocationSource({
    required this._metersPerSecond,
    this._interval = const Duration(seconds: 1),
  });

  /// How fast each route is walked, in meters per second.
  final double _metersPerSecond;

  /// How often a position is stated.
  final Duration _interval;

  void Function(List<double> position)? _deliver;
  FollowedRoute? _route;
  Timer? _timer;

  /// The number of the walk under way, moved on as each one ends, so a walk that a position it
  /// stated ended, by a stop or a new route, states nothing more.
  int _walk = 0;

  /// Begins walking the route followed, from its start, which it states at once, and every route
  /// followed after it.
  ///
  /// Starting a source that walks does nothing.
  @override
  void start(void Function(List<double> position) deliver) {
    if (_deliver != null) return;
    _deliver = deliver;
    _walkLine();
  }

  /// Ends the walk: nothing more is stated until the next [start].
  @override
  void stop() {
    _deliver = null;
    _end();
  }

  /// Walks [route] from its start, which it states at once where the source is started, or ends
  /// the walk where the navigation follows none.
  @override
  void follow(FollowedRoute? route) {
    _route = route;
    _walkLine();
  }

  @override
  String toString() =>
      'ReplayLocationSource($_metersPerSecond m/s every $_interval)';

  /// Walks the line held from its start, ending any walk before it: the start is stated now, and
  /// each later position at every `interval`.
  void _walkLine() {
    _end();
    final deliver = _deliver;
    final route = _route;
    if (deliver == null || route == null) return;
    // The length the route measured as it was followed, as `routeLengthMeters` measures its line.
    final measured = route.measured;
    final length = measured.isEmpty ? 0.0 : measured.last;
    // A speed that is no number above zero goes nowhere, nor does a line of no length.
    final moves =
        _metersPerSecond > 0 &&
        _metersPerSecond.isFinite &&
        length > 0 &&
        _interval > Duration.zero;
    final walk = _walk;
    final walking = _stopwatch()..start();
    final goesOn = _state(deliver, route, 0);
    // A stop or a new route the start brought about ended this walk as it was stated.
    if (walk != _walk || !goesOn || !moves) return;
    var walked = 0.0;
    _timer = Timer.periodic(_interval, (timer) {
      final seconds =
          walking.elapsedMicroseconds / Duration.microsecondsPerSecond;
      // A clock read back in time moves the traveller nowhere.
      walked = math.min(length, math.max(walked, _metersPerSecond * seconds));
      final goesOn = _state(deliver, route, walked);
      // A walk the position ended was cancelled as it ended.
      if (walk != _walk) return;
      if (!goesOn || walked >= length) _end();
    });
  }

  /// States the position [meters] along [route]'s line, and answers whether the walk goes on: a
  /// position the navigation refuses, one of a line whose vertices name no place, ends it.
  bool _state(
    void Function(List<double> position) deliver,
    FollowedRoute route,
    double meters,
  ) {
    try {
      deliver(positionAtMetersRoute(route, meters));
      return true;
    } on ArgumentError {
      return false;
    }
  }

  /// Ends the walk under way, if any.
  void _end() {
    _walk += 1;
    _timer?.cancel();
    _timer = null;
  }
}

/// A stopwatch on the device's monotonic clock, which no change of the device's time moves,
/// where the zone keeps the system's clock, and on the zone's own clock where it sets one, as
/// `fake_async` does: `package:clock`'s `clock` reads the wall clock by default, which a change
/// of the device's time moves back or ahead.
Stopwatch _stopwatch() {
  final zoned = clock;
  return identical(zoned, const Clock()) ? Stopwatch() : zoned.stopwatch();
}
