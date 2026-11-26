/// The copy a place's one-line summary is assembled from, in the reader's
/// language (`geo.profile.waypoint-summary`): the word for a place that is
/// equipped, and the clause each timing fact reads in.
///
/// The words are the caller's; only the assembly is the rule.
///
/// It holds functions, which Dart compares by identity, so two are never
/// compared: no rule needs to.
final class WaypointSummaryWords {
  /// The copy of a summary: the word for an equipped place and the three
  /// timing clauses.
  const WaypointSummaryWords({
    required this.amenities,
    required this.openingHours,
    required this.cutoffAt,
    required this.stop,
  });

  /// The word that says a place is equipped, the one a card heads its
  /// services with: `Services`.
  final String amenities;

  /// The clause of the opening hours, handed them as the place writes them:
  /// `open 8:00 to 18:00`.
  final String Function(String hours) openingHours;

  /// The clause of the cut-off, handed it as the caller's formatter spells
  /// it: `cut-off 09:00`.
  final String Function(String moment) cutoffAt;

  /// The clause of the planned stop, handed it as the duration formatter
  /// states it: `stop 15m`.
  final String Function(String elapsed) stop;
}
