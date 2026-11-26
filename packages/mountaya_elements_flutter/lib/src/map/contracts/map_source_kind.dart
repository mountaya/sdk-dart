/// What a map source serves, as MapLibre's style specification names a
/// source's `type`.
///
/// The set is open, as every wire word is, so a `switch` over one ends in a
/// default arm.
extension type const MapSourceKind(String value) implements String {
  /// Vector tiles.
  static const MapSourceKind vector = MapSourceKind('vector');

  /// Raster tiles.
  static const MapSourceKind raster = MapSourceKind('raster');

  /// An elevation raster's tiles, which a hillshade shades.
  static const MapSourceKind rasterDem = MapSourceKind('raster-dem');

  /// Features the app holds, drawn as they are.
  static const MapSourceKind geoJson = MapSourceKind('geojson');
}
