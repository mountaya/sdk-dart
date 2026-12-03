// GENERATED FILE. DO NOT EDIT.
//
// Printed by `mise run generate` from `sdk/elements/tokens.json` of
// mountaya/schemas, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// A value that is wrong here is a defect in the contract's table, fixed
// there and printed again, and the next print overwrites any edit
// (SPEC.md section 3).

/// The measures the elements are laid out by, as the `layout` of the contract's
/// tokens table names them, each spelled in lower camel case: `panel-width` is
/// `panelWidth`. A length is in logical pixels and a count of columns a whole
/// number, and each reads alike in both schemes. Every other size, radius,
/// font, padding and shadow offset is the platform's own.
abstract final class ElementLayout {
  /// The layout token `panel-layer-card-columns`: a count of columns.
  static const int panelLayerCardColumns = 3;

  /// The layout token `panel-layer-card-height`, in logical pixels.
  static const double panelLayerCardHeight = 77;

  /// The layout token `panel-layer-card-width`, in logical pixels.
  static const double panelLayerCardWidth = 98;

  /// The layout token `panel-narrow-bottom-inset`, in logical pixels.
  static const double panelNarrowBottomInset = 16;

  /// The layout token `panel-narrow-map-width`, in logical pixels.
  static const double panelNarrowMapWidth = 576;

  /// The layout token `panel-picture-height`, in logical pixels.
  static const double panelPictureHeight = 52;

  /// The layout token `panel-picture-height-narrow`, in logical pixels.
  static const double panelPictureHeightNarrow = 40;

  /// The layout token `panel-preference-card-columns`: a count of columns.
  static const int panelPreferenceCardColumns = 2;

  /// The layout token `panel-preference-card-height`, in logical pixels.
  static const double panelPreferenceCardHeight = 57;

  /// The layout token `panel-preference-card-width`, in logical pixels.
  static const double panelPreferenceCardWidth = 152;

  /// The layout token `panel-width`, in logical pixels.
  static const double panelWidth = 340;

  /// The layout token `readout-width`, in logical pixels.
  static const double readoutWidth = 288;

  /// The layout token `watermark-inset`, in logical pixels.
  static const double watermarkInset = -4;

  /// The layout token `watermark-width`, in logical pixels.
  static const double watermarkWidth = 180;
}
