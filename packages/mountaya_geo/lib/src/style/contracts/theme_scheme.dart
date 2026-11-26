/// The colour scheme an element is drawn under, light or dark, each spelled as
/// `geo/theme-tokens.json` spells it (`geo.style.theme-tokens`).
///
/// It names no platform's scheme, so it builds and compares on every target: a
/// widget reads the brightness its platform draws under into it.
enum ThemeScheme {
  /// The light scheme, under which every token reads its light value.
  light,

  /// The dark scheme, under which a token reads its dark value where it states
  /// one.
  dark,
}
