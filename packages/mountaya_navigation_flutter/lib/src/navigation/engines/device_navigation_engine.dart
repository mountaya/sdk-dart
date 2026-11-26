import 'package:mountaya_geo/mountaya_geo.dart'
    show
        NavigationEngine,
        NavigationRouteSource,
        NavigationState,
        RouteFollowingEngine;

import '../../guidance/engines/guidance_engine.dart';
import '../../seams/contracts/location_source.dart';
import '../../seams/contracts/navigation_voice.dart';
import '../../seams/engines/inert_location_source.dart';
import '../../seams/engines/inert_navigation_voice.dart';

/// The `NavigationEngine` a Flutter app navigates with: Geo's machine, `RouteFollowingEngine`,
/// with the device beside it, and guidance that says each maneuver aloud before the traveller
/// reaches it.
///
/// Every number and every word it reports is Geo's, so it answers exactly as
/// `ScriptedNavigationEngine` answers in an app's tests and as the other SDKs' engines answer: the
/// status, the progress, the arrival and the route requests are the machine's, and [state] and
/// [subscribe]'s states are the machine's own. It differs from the machine only in where a position comes from
/// and in what it says.
///
/// Its seams are given at construction:
///
/// - `route`, the host's call for a route, one line over its own client, answering the
///   `NavigationRoute` to follow (`NavigationRouteSource`).
/// - `location`, where positions come from: `DeviceLocationSource` for the device's own,
///   `ReplayLocationSource` to walk each route followed, `LocationSource.fromStream` or another of
///   the app's own, or the default `InertLocationSource`, where the app hands each position to
///   [setPosition]. It runs from the first [start] to [stop] or [close], each position it states
///   read as [setPosition] reads one, a refused one thrown back to it, and it is told of each route
///   followed, `LocationSource.follow`, once the engine follows it.
/// - `voice`, which says each maneuver: `SpeechNavigationVoice` in the host's words, the app's own
///   `NavigationVoice`, or the default `InertNavigationVoice`, which says nothing.
///
/// The guidance says each route it follows by Geo's plan, `guidancePlanOf`: each maneuver is
/// announced from the step that leads to it, 50 m before that step's end, or as the step begins
/// where it is shorter; the departure as the first step begins; nothing from the last step. Two
/// maneuvers on one vertex, a step of no length between them, are both said, the second at the
/// vertex; of three or more, the first and the last; and where steps of no length open the route,
/// the departure is not said, and the last maneuver of the opening vertex is said as the walk
/// begins. At each state the machine commits, the prompt due is Geo's `duePrompt`, read on the
/// step Geo's progress names, from the distance left to its end, and is said once per route, only
/// while the navigation is `navigating`, as the contract has an engine that speaks say it. A route
/// that lands while a position is held says nothing until that position is read on it, and a new
/// route, a stop and a close hush the voice.
///
/// ```dart
/// final navigation = DeviceNavigationEngine<DirectionsInput>(
///   route: (input, signal) => yourRouteSource(input, signal),
///   location: DeviceLocationSource(),
///   voice: SpeechNavigationVoice(words: yourWords, language: 'fr-FR'),
/// );
/// navigation.start(input);
/// ```
///
/// It reads no clock: a position is judged by where it is, and the one seam that waits, a replay,
/// waits on the zone's timers. It never asks for location access and never keeps reading with the
/// screen off unless its source was made to: both are the app's. The engine is closed by whoever
/// constructed it, and it closes none of the seams it was handed: the app that made a location
/// source or a voice closes it. [Request] is what the app asks a route for.
final class DeviceNavigationEngine<Request>
    implements NavigationEngine<Request> {
  /// Creates an engine that is idle, asks [route] for each route it follows, reads positions from
  /// [location] and says each maneuver through [voice].
  DeviceNavigationEngine({
    required NavigationRouteSource<Request> route,
    this._location = const InertLocationSource(),
    NavigationVoice voice = const InertNavigationVoice(),
  }) : _source = route,
       _guidance = GuidanceEngine(voice: voice);

  final NavigationRouteSource<Request> _source;
  final LocationSource _location;
  final GuidanceEngine _guidance;

  /// The machine, which tells the guidance each state it commits, inline, before [subscribe]'s stream is told
  /// it.
  late final RouteFollowingEngine<Request> _following =
      RouteFollowingEngine<Request>(route: _source, onChanged: _changed);

  /// Whether the machine holds a position, which it reads against each route that lands.
  bool _holdsPosition = false;

  /// Whether the location source runs, from the first start to a stop.
  bool _locating = false;

  /// Whether a stop is handing the machine its command, whose state [_halt] keeps to.
  bool _halting = false;

  bool _closed = false;

  /// The navigation as it stands, `NavigationState.idle` before the first command.
  @override
  NavigationState get state => _following.state;

  /// Every state that differs from the one before it, in order, as a broadcast stream: a listener
  /// is told the changes after it subscribes, so a reader takes [state] first.
  ///
  /// [close] ends every stream it returned; one read after [close] delivers the last state and
  /// ends.
  @override
  Stream<NavigationState> subscribe() => _following.subscribe();

  /// Asks for a route to follow for [request], and follows it once it lands; the first start, and
  /// the first after a stop, starts the location source.
  @override
  void start(Request request) {
    if (_closed) return;
    _following.start(request);
    if (_locating || _closed) return;
    _locating = true;
    _location.start(setPosition);
  }

  /// Asks for a new route for [request] from where the traveller is, where the navigation is
  /// `off-route`, and does nothing in any other status.
  @override
  void reroute(Request request) {
    if (_closed) return;
    _following.reroute(request);
  }

  /// States where the traveller is and reads it against the route followed, or keeps it for the
  /// route that lands next, and says the prompt it finds due.
  ///
  /// A position that names no place is refused with an [ArgumentError] naming the value, and
  /// changes nothing; one the location source stated is thrown back to it.
  @override
  void setPosition(List<double> position) {
    if (_closed) return;
    _following.setPosition(position);
    _holdsPosition = true;
  }

  /// Ends the navigation: it is `idle` again, holds no route, abandons the route requests, stops
  /// the location source and hushes the voice.
  ///
  /// The last position is kept, and read against the next route that lands.
  @override
  void stop() {
    if (_closed) return;
    _halting = true;
    try {
      _following.stop();
    } finally {
      _halting = false;
    }
    _halt();
  }

  /// Abandons the route requests, ends every stream [subscribe] returned, stops the location source
  /// and hushes the voice, and makes every later command do nothing; [state] stays as it was.
  ///
  /// It closes neither the source nor the voice. Calling it again does nothing.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _following.close();
    _halt();
  }

  /// Called with each state the machine commits, in order and before [subscribe]'s stream is: the
  /// guidance keeps to its route, the location source is told of a route that lands, and the prompt
  /// due is said.
  void _changed(NavigationState state) {
    if (_closed || _halting) return;
    if (_guidance.follow(state.route)) _location.follow(state.route);
    // A route that lands while a position is held is read at that position next, and guided
    // there, so the route unread says no prompt.
    if (state.route != null && state.progress == null && _holdsPosition) {
      return;
    }
    _guidance.guide(state);
  }

  /// Stops the positions and what is being said, and forgets the route guided.
  void _halt() {
    if (_locating) {
      _locating = false;
      _location.stop();
    }
    _guidance.halt();
    _location.follow(null);
  }
}
