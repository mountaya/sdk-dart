/// One figure the stat strip over a profile can state
/// (`geo.profile.stat-strip`), each spelled by its contract [id].
enum StatStripStat {
  /// The itinerary's length, or the cursor's distance while a scrub stands.
  distance('distance'),

  /// The seconds the itinerary is expected to take.
  duration('duration'),

  /// The meters the itinerary climbs.
  ascent('ascent'),

  /// The meters the itinerary loses.
  descent('descent'),

  /// The itinerary's highest altitude, or the cursor's while a scrub stands.
  elevation('elevation'),

  /// The itinerary's steepest grade, or the grade at the cursor while a scrub
  /// stands.
  grade('grade'),

  /// The itinerary's hardest difficulty, as it writes it.
  difficulty('difficulty');

  const StatStripStat(this.id);

  /// The figure as `geo/profile-stat-strip.json` spells it.
  final String id;
}
