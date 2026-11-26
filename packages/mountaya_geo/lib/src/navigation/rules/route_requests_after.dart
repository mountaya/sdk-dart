import '../contracts/route_request_event.dart';
import '../contracts/route_requests.dart';

/// What an event leaves of a navigation's route requests: the requests held,
/// the one to send now with the ticket it leaves under, or `null` where none
/// leaves, and whether the answer the event carries is acted on.
typedef RouteRequestsOutcome<Request> = ({
  RouteRequests<Request> state,
  ({Request request, int ticket})? send,
  bool deliver,
});

/// What [event] leaves of a navigation's route requests [state]
/// (`geo.navigation.route-request`).
///
/// At most one request is in flight. A request is sent at once where none is,
/// and otherwise waits, in the place of any already waiting, so only the
/// newest waits: dropping it instead would lose the newest destination a
/// traveller asked for. An answer to the request in flight is acted on where
/// nothing waits; where a request waits, the answer is to a question already
/// replaced, so it is dropped and the waiting request is sent in its place.
/// An answer to any other ticket, one a cancel abandoned, is dropped. A
/// cancel drops the waiting request and abandons the one in flight, so the
/// next request is sent at once.
///
/// Stated as a pure transition over a value, so the engine that sends the
/// requests holds one field and decides nothing of this itself.
RouteRequestsOutcome<Request> routeRequestsAfter<Request>(
  RouteRequests<Request> state,
  RouteRequestEvent<Request> event,
) => switch (event) {
  RouteRequestMade(:final request) =>
    state.inFlight == null
        ? _sending(state, request)
        : (
            state: RouteRequests(
              inFlight: state.inFlight,
              sent: state.sent,
              waiting: (request: request),
            ),
            send: null,
            deliver: false,
          ),
  RouteRequestAnswered(:final ticket) => switch (state.waiting) {
    _ when ticket != state.inFlight => (
      state: state,
      send: null,
      deliver: false,
    ),
    null => (
      state: RouteRequests(inFlight: null, sent: state.sent, waiting: null),
      send: null,
      deliver: true,
    ),
    (:final request) => _sending(state, request),
  },
  RouteRequestsCancelled() => (
    state: RouteRequests(inFlight: null, sent: state.sent, waiting: null),
    send: null,
    deliver: false,
  ),
};

/// Sends [request] under the next ticket, with nothing left waiting.
RouteRequestsOutcome<Request> _sending<Request>(
  RouteRequests<Request> state,
  Request request,
) {
  final ticket = state.sent + 1;
  return (
    state: RouteRequests(inFlight: ticket, sent: ticket, waiting: null),
    send: (request: request, ticket: ticket),
    deliver: false,
  );
}
