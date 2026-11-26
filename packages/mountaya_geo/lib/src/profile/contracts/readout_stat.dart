/// One figure a profile's cursor readout can state
/// (`geo.profile.cursor-readout`), each spelled by its contract [id].
enum ReadoutStat {
  /// The sample's distance from the start of the itinerary.
  distance('distance'),

  /// The sample's altitude.
  elevation('elevation'),

  /// The meters climbed from the start of the itinerary to the sample.
  ascent('ascent'),

  /// The meters lost from the start of the itinerary to the sample.
  descent('descent');

  const ReadoutStat(this.id);

  /// The figure as `geo/profile-cursor-readout.json` spells it.
  final String id;
}
