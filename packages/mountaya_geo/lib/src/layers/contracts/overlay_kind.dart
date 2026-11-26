/// How an overlay of the layers catalogue draws: a classic one replaces the
/// classic one drawn before it, and an enrichment stacks over whatever is
/// drawn (`geo.layers.overlay-lookup`).
///
/// A map draws the two through two calls, so a lookup may name the kind it
/// draws.
enum OverlayKind {
  /// An overlay that replaces the one drawn before it: the overlays of every
  /// category but one.
  classic,

  /// An overlay that stacks: those of the category whose slug is
  /// `enrichment`.
  enrichment,
}
