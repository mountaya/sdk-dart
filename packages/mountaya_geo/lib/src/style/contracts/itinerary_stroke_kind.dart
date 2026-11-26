/// Which of the three strokes an itinerary drawn from data is drawn with
/// (`geo.style.itinerary-stroke`), each spelled as the fixture spells it.
enum ItineraryStrokeKind {
  /// The solid stroke.
  line,

  /// The provisional stroke: a suggested alternative, an unchosen candidate or
  /// a draft not yet confirmed, dashed and muted so it reads as secondary
  /// without reading as another kind of line.
  dashed,

  /// The halo beneath a stroke, wider than it at every stop, which keeps the
  /// line legible over relief and over an overlay.
  casing,
}
