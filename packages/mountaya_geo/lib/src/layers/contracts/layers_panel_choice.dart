/// The choice a section of a layers picker makes (`geo.layers.picker-rows`):
/// one base map among the catalogue's terrains, each enrichment on or off by
/// itself, one classic overlay among every classic category's at once, or the
/// moment the map shows.
enum LayersPanelChoice {
  /// One base map among the catalogue's terrains, offered as picture cards.
  terrain('terrain'),

  /// One classic overlay among those of every classic category, offered as
  /// picture cards one category at a time.
  overlay('overlay'),

  /// Each enrichment of a category whose overlays stack, on or off by itself,
  /// offered as switches.
  enrichment('enrichment'),

  /// The moment the map shows, offered as a time slider where the host offers
  /// it, a section of no row.
  time('time');

  const LayersPanelChoice(this.id);

  /// The choice as `geo/layers-picker-rows.json` spells it.
  final String id;
}
