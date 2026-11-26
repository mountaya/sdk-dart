import '../../generated/element_tokens.dart' as generated;

/// Every colour, shadow and dash the elements are drawn with, as the
/// contract's tokens table names them, printed whole from it, each token a
/// member spelled in lower camel case: `control-bg` is `controlBg`.
///
/// A consumer restyles the elements by copying `ElementTokens.standard` with
/// the tokens it changes, `ElementTokens.standard.copyWith(accent: ThemeToken(
/// light: HexColor(hex: '#e9501e')))`, and reads a token under a scheme through
/// `themeTokenValue` (`geo.style.theme-tokens`). The type is the printed one,
/// aliased here so a consumer names it from the style topic.
typedef ElementTokens = generated.ElementTokens;
