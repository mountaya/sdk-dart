/// The status a navigation is in, one of a closed set, so a renderer draws
/// every status there is and a test names every transition
/// (`geo.navigation.status`).
///
/// The values are declared in the order the contract lists them, from [idle]:
/// asking for a first route, following one, off it, asking for a new one from
/// there, at its end, and with no route to follow after a first request
/// failed. What moves a navigation from one to another is the contract's
/// closed table, which every engine holds.
enum NavigationStatus {
  /// Following nothing, and asking for nothing: where a navigation starts, and
  /// where a stop leaves it.
  idle('idle'),

  /// Asking for a first route, with none to follow yet.
  routing('routing'),

  /// Following a route, on it.
  navigating('navigating'),

  /// Following a route, more than the off-route threshold from it.
  offRoute('off-route'),

  /// The state of being off the route, asking for a new one from there, and
  /// still following the one held.
  rerouting('rerouting'),

  /// The state of being on the route, with no distance left to its end.
  arrived('arrived'),

  /// A first route was asked for and failed, so there is no route to follow.
  failed('failed');

  const NavigationStatus(this.id);

  /// The status's id, as the contract spells it.
  final String id;
}
