/// What kind of wire value a `SearchLabel` names, each named as the fixtures
/// of `geo.search.describe` name it: a place's or a point of interest's
/// category as the Data API spells it, or a way's `highway`, `sac_scale` or
/// `surface` tag as OpenStreetMap spells it.
enum SearchLabelKind {
  /// A geocoded place's category, `POPULATED_PLACE`.
  placeCategory,

  /// A point of interest's category, `HUT`.
  poiCategory,

  /// A way's `highway` tag: `path`, `track`, `footway`.
  highway,

  /// A way's `sac_scale` grade: `mountain_hiking`, `alpine_hiking`.
  sacScale,

  /// A way's `surface` tag, worded as the whole token, `gravel surface`, since
  /// where the word goes is the language's.
  surface,
}
