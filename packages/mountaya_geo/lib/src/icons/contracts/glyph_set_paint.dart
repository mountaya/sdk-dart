/// How a glyph set's glyphs are drawn, each spelled as the glyph table writes
/// it: each shape filled, or each shape stroked.
enum GlyphSetPaint {
  /// A paint that fills each shape in the current colour and strokes none.
  fill,

  /// A paint that strokes each shape in the current colour at the set's width
  /// and fills none.
  stroke,
}
