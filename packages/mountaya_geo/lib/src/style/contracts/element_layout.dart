import '../../generated/element_layout.dart' as generated;

/// The measures the elements are laid out by, as the `layout` of the
/// contract's tokens table names them, printed whole from it, each a constant
/// spelled in lower camel case: `panel-width` is `ElementLayout.panelWidth`.
///
/// A length is in logical pixels, the unit a Flutter logical pixel is, and a
/// count of columns a whole number; each reads alike in both schemes, and no
/// consumer restyles it. `panelLayout` reads the panels' measures
/// (`geo.panels.layout`), and the map draws its readout and its watermark by
/// theirs. The type is the printed one, aliased here so a consumer names it
/// from the style topic.
typedef ElementLayout = generated.ElementLayout;
