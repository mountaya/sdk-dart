/// What happens to a navigation's route requests
/// (`geo.navigation.route-request`): a request made, the request sent under
/// a ticket answered, or everything abandoned.
///
/// Internal, as the rule over it is. A closed family, so the rule's `switch`
/// over it is exhaustive.
sealed class RouteRequestEvent<Request> {
  const RouteRequestEvent();
}

/// A request is made: [request], as the host made it.
final class RouteRequestMade<Request> extends RouteRequestEvent<Request> {
  /// The making of [request].
  const RouteRequestMade(this.request);

  /// The request, as it was made.
  final Request request;
}

/// The request sent under [ticket] answers, with a route or a failure alike.
final class RouteRequestAnswered<Request> extends RouteRequestEvent<Request> {
  /// The answer to the request sent under [ticket].
  const RouteRequestAnswered(this.ticket);

  /// The ticket the answered request left under.
  final int ticket;
}

/// The abandonment of everything: the request waiting, and the one in flight.
final class RouteRequestsCancelled<Request> extends RouteRequestEvent<Request> {
  /// The abandonment of every request held.
  const RouteRequestsCancelled();
}
