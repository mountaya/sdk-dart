/// The name of a panel a control opens beside it: one a control stack ships,
/// [layers], [pois] or [preferences], or one of the app's own, by a name of its
/// own (`PanelControl`).
///
/// A stack holds one panel open at a time.
///
/// Two are equal where their names are.
extension type const MapPanel(String name) {
  /// The base-map and overlay picker, `LayersPanel`.
  static const MapPanel layers = MapPanel('layers');

  /// The points-of-interest picker, `PoiPanel`.
  static const MapPanel pois = MapPanel('pois');

  /// The units and language picker, `PreferencesPanel`.
  static const MapPanel preferences = MapPanel('preferences');
}
