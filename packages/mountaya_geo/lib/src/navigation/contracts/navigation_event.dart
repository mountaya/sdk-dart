/// Everything a navigation is told, one of a closed set, in the order the
/// contract lists them: a route asked for, the answer to the request it acts
/// on, a position read against the route followed, a new route asked for from
/// the traveller's position, the arrival, and the end
/// (`geo.navigation.status`).
///
/// Internal, as the table it moves a status by is: a consumer observes the
/// status an engine reports, and tells the engine what to do through its
/// commands, never by naming an event.
enum NavigationEvent {
  /// A route was asked for, to a new destination.
  start('start'),

  /// The route request the navigation acts on answered a route.
  routeReceived('route-received'),

  /// The route request the navigation acts on failed.
  routeFailed('route-failed'),

  /// A position was read within the off-route threshold of the route
  /// followed.
  onRoute('on-route'),

  /// A position was read past the off-route threshold of the route followed.
  offRoute('off-route'),

  /// A new route was asked for, from where the traveller is.
  reroute('reroute'),

  /// The traveller arrived.
  arrived('arrived'),

  /// The navigation ended.
  stop('stop');

  const NavigationEvent(this.id);

  /// The event's id, as the contract spells it.
  final String id;
}
