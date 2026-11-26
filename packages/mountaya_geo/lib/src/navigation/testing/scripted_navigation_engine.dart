import '../contracts/navigation_engine.dart';
import '../contracts/navigation_state.dart';
import '../engines/route_following_engine.dart';
import 'scripted_route_request.dart';

/// A [NavigationEngine] for an app's own tests: its route requests are
/// answered by the test, when the test says and as it says, and everything
/// else is the contract's.
///
/// It follows a route exactly as every engine does, on the same machine,
/// `RouteFollowingEngine`, so a state it reports is one a navigation reports:
/// the status the contract's table moves it to, the progress a position
/// reads, the arrival. It loads no native code and starts no request of its
/// own, so it runs on the Dart VM and in a widget test alike, and each
/// command has its effect before it returns: [state] after a command, or
/// after an answer, is the state it left.
///
/// Each request it sends is in [sent], in the order they left, and the test
/// answers one with a route or a failure. At most one is in flight, as the
/// contract says: a start made meanwhile waits and is sent once the answer
/// lands, and a stop or a close abandons the request in flight, whose answer
/// is then dropped.
///
/// ```dart
/// final navigation = ScriptedNavigationEngine<String>();
/// navigation.start('summit');
/// navigation.sent.single.answer(
///   const NavigationRoute(line: [[0, 0], [0.01, 0]], duration: 600),
/// );
/// navigation.setPosition([0.005, 0]);
/// expect(navigation.state.status, NavigationStatus.navigating);
/// ```
///
/// [Request] is what the app asks a route for, kept as it was made in each
/// [ScriptedRouteRequest].
final class ScriptedNavigationEngine<Request>
    implements NavigationEngine<Request> {
  /// An engine that is idle and has sent nothing.
  ScriptedNavigationEngine();

  final List<ScriptedRouteRequest<Request>> _sent = [];

  /// Each request sent, by the ticket it left under: a request abandoned
  /// before it left skips its ticket.
  final Map<int, ScriptedRouteRequest<Request>> _byTicket = {};

  late final RouteFollowingEngine<Request> _following =
      RouteFollowingEngine<Request>.scripted(send: _record, abandon: _abandon);

  /// Every route request the engine sent, in the order they left, each
  /// answered when and how the test says: a snapshot, which a later request
  /// does not change.
  List<ScriptedRouteRequest<Request>> get sent => List.unmodifiable(_sent);

  @override
  NavigationState get state => _following.state;

  @override
  Stream<NavigationState> subscribe() => _following.subscribe();

  @override
  void start(Request request) => _following.start(request);

  @override
  void reroute(Request request) => _following.reroute(request);

  @override
  void setPosition(List<double> position) => _following.setPosition(position);

  @override
  void stop() => _following.stop();

  @override
  void close() => _following.close();

  /// Keeps the request the machine sent under [ticket], answered through it.
  void _record(Request request, int ticket) {
    final sent = ScriptedRouteRequest<Request>(
      request,
      route: (route) => _following.deliverRoute(ticket, route),
      failure: (cause, stackTrace) =>
          _following.deliverFailure(ticket, cause, stackTrace),
    );
    _sent.add(sent);
    _byTicket[ticket] = sent;
  }

  /// Marks the request sent under [ticket] abandoned.
  void _abandon(int ticket) => _byTicket[ticket]?.abandon();
}
