import '../../state/contracts/engine.dart';
import 'navigation_state.dart';

/// Following a route: the route requests, the status, the progress and the
/// arrival, reported as one [state] a renderer draws.
///
/// An app codes against it without linking the engine underneath, and every
/// engine answers it alike, since every engine is `RouteFollowingEngine` and
/// every decision it makes is a rule of the contract's (`sdk/SPEC.md` §14):
///
/// - **A route is asked for by [start]**, and at most one request is in
///   flight: one made meanwhile waits, the newest in the place of any already
///   waiting, and the answer to a request something waits behind is dropped
///   for the waiting one, which is sent in its place
///   (`geo.navigation.route-request`).
/// - **A position moves the status.** Each one [setPosition] states is read
///   against the route held, whatever the status: the progress first
///   (`geo.navigation.progress`), then whether the traveller is more than
///   50 m from the route (`geo.navigation.off-route`), then, on the route with
///   progress standing at its end, the arrival. The status moves only as the
///   contract's table moves it (`geo.navigation.status`).
/// - **A new route is asked for by [reroute]**, which the table takes only off
///   the route and never while a new route is awaited, so the host decides
///   when to ask and an engine asks at most once per answer: there is no
///   automatic retry.
///
/// [subscribe]'s stream is told a state only where it differs from the one held, by Geo's
/// equality, one per command at most, but for a route that lands while a
/// position is held: the route is reported, then that position's reading on
/// it. Each command has its effect before it returns. After [close], every
/// command does nothing and [state] stays as it was.
///
/// [Request] is what the host asks a route for, a destination, waypoints or a
/// segment's id, handed to the engine's route source as it is.
abstract interface class NavigationEngine<Request>
    implements Engine<NavigationState> {
  /// The navigation as it stands, `NavigationState.idle` before the first
  /// command.
  @override
  NavigationState get state;

  /// Every state that differs from the one before it, in order, as a
  /// broadcast stream: a listener is told the changes after it subscribes,
  /// never the state it subscribed on, so a reader takes [state] first.
  ///
  /// [close] ends every stream it returned, after the states already told;
  /// one read after [close] delivers the last state and ends.
  @override
  Stream<NavigationState> subscribe();

  /// Asks for a route to follow for [request], and follows it once it lands.
  ///
  /// The navigation is `routing` until the answer, and drops the route it
  /// held and its reading, since a new start is a new destination. Where a
  /// request is in flight this one waits for its answer, and a later start
  /// takes its place.
  void start(Request request);

  /// Asks for a new route for [request] from where the traveller is, where
  /// the navigation is `off-route`, and does nothing in any other status.
  ///
  /// On the route there is nothing to replace, and while a new route is
  /// awaited its answer decides. The route held stays followed until the new
  /// one lands, and stays where the new one fails.
  void reroute(Request request);

  /// States where the traveller is, [position] being `[longitude, latitude]`
  /// in degrees with an optional altitude the engine does not read, and reads
  /// it against the route followed.
  ///
  /// With no route held it is kept, and read against the route that lands
  /// next; a stop keeps it too. The engine copies it, so a host that reuses
  /// one list for every fix moves nothing held. A position that names no
  /// place, its longitude or its latitude missing or not finite, is refused
  /// with an [ArgumentError] naming the value, and changes nothing.
  void setPosition(List<double> position);

  /// Ends the navigation: it is `idle` again, holds no route, and abandons
  /// the route request in flight and the one waiting, so the next start is
  /// sent at once and a late answer is dropped.
  void stop();

  /// Abandons the route requests, ends every stream [subscribe] returned, and
  /// makes every later command do nothing; [state] stays as it was.
  ///
  /// Calling it again does nothing.
  @override
  void close();
}
