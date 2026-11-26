/// How an elevation tile's pixel stands for a height, as the `encoding` of
/// its source's TileJSON names it (`geo.terrain.elevation-decode`).
///
/// The set is open, as the wire's spelling is: an encoding a later source
/// names reads through as its text, and [decodeElevation] reads no height
/// from it. Two compare as their text does, letter case included.
extension type const ElevationEncoding(String id) {
  /// `mapbox`: -10000 + (R × 65536 + G × 256 + B) × 0.1 meters, the style
  /// specification's default for a `raster-dem` source.
  static const ElevationEncoding mapbox = ElevationEncoding('mapbox');

  /// `terrarium`: R × 256 + G + B / 256 - 32768 meters.
  static const ElevationEncoding terrarium = ElevationEncoding('terrarium');
}
