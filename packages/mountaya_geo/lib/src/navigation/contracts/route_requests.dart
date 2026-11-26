import 'package:meta/meta.dart';

/// What a navigation holds of its route requests
/// (`geo.navigation.route-request`): the ticket of the one in flight, how
/// many it has sent, and the one waiting behind it.
///
/// A request leaves under a ticket, the count of requests sent with it, so an
/// answer names the request it answers by the ticket it left under. Internal,
/// as the rule over it is: a consumer observes which route an engine follows,
/// never its tickets.
@immutable
final class RouteRequests<Request> {
  /// The requests held: [inFlight], [sent] and [waiting].
  const RouteRequests({
    required this.inFlight,
    required this.sent,
    required this.waiting,
  });

  /// A navigation that has sent nothing and holds nothing waiting.
  const RouteRequests.atRest() : inFlight = null, sent = 0, waiting = null;

  /// The ticket of the request in flight, or `null` where none is.
  final int? inFlight;

  /// How many requests have been sent, which is the ticket the last one left
  /// under.
  final int sent;

  /// The request waiting for the one in flight to answer, or `null` where
  /// none waits: a record, so a request that is itself `null` still waits.
  final ({Request request})? waiting;
}
