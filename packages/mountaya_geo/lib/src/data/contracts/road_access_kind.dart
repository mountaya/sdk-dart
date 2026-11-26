/// The kind a restricted stretch of a route is shown as, on a map and in a
/// prompt (`geo.data.road-access-kinds`), each spelled by its contract [id].
///
/// The members are listed most severe first, so of two kinds the one with the
/// lower `index` is the more severe, and a stretch is shown as the most
/// severe kind among its access values.
enum RoadAccessKind {
  /// No access at all: `no`.
  forbidden('forbidden'),

  /// The owner and their guests alone: `private`.
  private('private'),

  /// Whoever holds an individual permit: `permit`.
  permit('permit'),

  /// Vehicles servicing the way or the premises on it: `service`.
  service('service'),

  /// Traffic to a place on the way alone, never through it: `destination`,
  /// `customers` and `delivery`.
  localAccess('local-access'),

  /// A restriction that names no one, or whose nature is not recorded:
  /// `restricted` and `unknown`, and a value the rule's table does not name,
  /// so a restriction the vocabulary gains later is never shown as none.
  restricted('restricted');

  const RoadAccessKind(this.id);

  /// The kind as `geo/road-access-kinds.json` spells it, `local-access`.
  final String id;
}
