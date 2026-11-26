/// Where an amenity's badge stands, which decides what is written in its place
/// where the installed set cannot draw its glyph (`badgeFallback`).
enum BadgeSurface {
  /// A table's cell, with room for the amenity's name.
  cell,

  /// A profile's narrow stack of badges, with room for a letter.
  stack,

  /// A badge beside a label of its own, which names the amenity already.
  labelled,
}
