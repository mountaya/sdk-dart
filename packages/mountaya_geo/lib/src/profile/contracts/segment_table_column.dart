/// One column a segment table draws for itself
/// (`geo.profile.segment-table-cells`), each spelled by its contract [id].
enum SegmentTableColumn {
  /// The leg's name.
  segment('segment'),

  /// The whole itinerary's sparkline with the leg's own stretch lit.
  profile('profile'),

  /// The leg's length over the running distance.
  distance('distance'),

  /// The leg's climb and loss over the running climb.
  elevation('elevation'),

  /// The leg's altitude band.
  altitude('altitude'),

  /// The leg's expected duration.
  duration('duration'),

  /// The leg's difficulty, as the itinerary writes it.
  difficulty('difficulty');

  const SegmentTableColumn(this.id);

  /// The column as `geo/profile-segment-table-cells.json` spells it.
  final String id;
}
