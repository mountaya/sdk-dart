/// How each end of a stroked line is drawn, by the keyword SVG spells it with.
enum LineCap {
  /// A cap that ends a line where it ends.
  butt('butt'),

  /// A cap that ends a line in a half disc as wide as the stroke, so a line of
  /// no length is a dot.
  round('round'),

  /// A cap that ends a line half the stroke's width past where it ends.
  square('square');

  const LineCap(this.id);

  /// The cap as SVG spells it.
  final String id;
}
