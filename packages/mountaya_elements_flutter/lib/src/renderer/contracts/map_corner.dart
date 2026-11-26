/// The corner of a map a control stack sits in, as the reader sees it on
/// screen: top right unless the app names another.
///
/// Each name is the physical corner, left and right whatever way the text
/// around the map runs, as `sdk-swift`'s `MapCorner.alignment(in:)` maps it:
/// [topRight] is the visual top right in a right-to-left layout too, and the
/// watermark, which a map draws at the visual top left of its safe area in
/// every direction, stands in the corner [topRight] leaves free.
enum MapCorner {
  /// The map's top right corner, where a stack sits unless another is named.
  topRight,

  /// The map's top left corner, where the watermark stands, which a stack
  /// there starts below.
  topLeft,

  /// The map's bottom right corner.
  bottomRight,

  /// The map's bottom left corner.
  bottomLeft,
}
