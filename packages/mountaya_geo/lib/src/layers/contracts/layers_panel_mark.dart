/// What a row of a layers picker shows beside its label
/// (`geo.layers.picker-rows`).
enum LayersPanelMark {
  /// An entry out of the viewer's reach, shown whether or not the selection
  /// holds it.
  lock('lock'),

  /// An entry the selection holds.
  tick('tick');

  const LayersPanelMark(this.id);

  /// The mark as `geo/layers-picker-rows.json` spells it.
  final String id;
}
