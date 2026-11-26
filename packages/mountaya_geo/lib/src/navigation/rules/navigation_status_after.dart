import '../contracts/navigation_event.dart';
import '../contracts/navigation_status.dart';

/// The status [event] moves a navigation in [status] to: the contract's
/// closed table, written out cell by cell rather than derived, so it reads as
/// the contract states it (`geo.navigation.status`).
///
/// A `start` moves every status to `routing` and a `stop` every status to
/// `idle`. A first route that fails is `failed`, since there is nothing to
/// follow, while a new route that fails leaves the traveller `off-route`,
/// still on the route they hold: a reroute fails where the signal does, which
/// is where a traveller most needs the route they already have. While a new
/// route is awaited a position on or off the route moves nothing, so the
/// answer decides, and an answer the navigation is not awaiting moves nothing
/// either.
NavigationStatus navigationStatusAfter(
  NavigationStatus status,
  NavigationEvent event,
) => switch (status) {
  NavigationStatus.idle => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.idle,
    NavigationEvent.routeFailed => NavigationStatus.idle,
    NavigationEvent.onRoute => NavigationStatus.idle,
    NavigationEvent.offRoute => NavigationStatus.idle,
    NavigationEvent.reroute => NavigationStatus.idle,
    NavigationEvent.arrived => NavigationStatus.idle,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.routing => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.navigating,
    NavigationEvent.routeFailed => NavigationStatus.failed,
    NavigationEvent.onRoute => NavigationStatus.routing,
    NavigationEvent.offRoute => NavigationStatus.routing,
    NavigationEvent.reroute => NavigationStatus.routing,
    NavigationEvent.arrived => NavigationStatus.routing,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.navigating => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.navigating,
    NavigationEvent.routeFailed => NavigationStatus.navigating,
    NavigationEvent.onRoute => NavigationStatus.navigating,
    NavigationEvent.offRoute => NavigationStatus.offRoute,
    NavigationEvent.reroute => NavigationStatus.navigating,
    NavigationEvent.arrived => NavigationStatus.arrived,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.offRoute => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.offRoute,
    NavigationEvent.routeFailed => NavigationStatus.offRoute,
    NavigationEvent.onRoute => NavigationStatus.navigating,
    NavigationEvent.offRoute => NavigationStatus.offRoute,
    NavigationEvent.reroute => NavigationStatus.rerouting,
    NavigationEvent.arrived => NavigationStatus.arrived,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.rerouting => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.navigating,
    NavigationEvent.routeFailed => NavigationStatus.offRoute,
    NavigationEvent.onRoute => NavigationStatus.rerouting,
    NavigationEvent.offRoute => NavigationStatus.rerouting,
    NavigationEvent.reroute => NavigationStatus.rerouting,
    NavigationEvent.arrived => NavigationStatus.arrived,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.arrived => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.arrived,
    NavigationEvent.routeFailed => NavigationStatus.arrived,
    NavigationEvent.onRoute => NavigationStatus.arrived,
    NavigationEvent.offRoute => NavigationStatus.arrived,
    NavigationEvent.reroute => NavigationStatus.arrived,
    NavigationEvent.arrived => NavigationStatus.arrived,
    NavigationEvent.stop => NavigationStatus.idle,
  },
  NavigationStatus.failed => switch (event) {
    NavigationEvent.start => NavigationStatus.routing,
    NavigationEvent.routeReceived => NavigationStatus.failed,
    NavigationEvent.routeFailed => NavigationStatus.failed,
    NavigationEvent.onRoute => NavigationStatus.failed,
    NavigationEvent.offRoute => NavigationStatus.failed,
    NavigationEvent.reroute => NavigationStatus.failed,
    NavigationEvent.arrived => NavigationStatus.failed,
    NavigationEvent.stop => NavigationStatus.idle,
  },
};
