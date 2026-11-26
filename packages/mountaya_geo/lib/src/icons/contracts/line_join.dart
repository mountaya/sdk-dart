/// How a stroked line turns a corner, by the keyword SVG spells it with.
enum LineJoin {
  /// A join that turns a corner in arcs; a renderer that draws none draws a
  /// miter.
  arcs('arcs'),

  /// A join that cuts a corner off.
  bevel('bevel'),

  /// A join that turns a corner sharp, up to the miter limit.
  miter('miter'),

  /// A join that turns a corner sharp and clips it at the miter limit; a
  /// renderer that draws no clipped miter draws a miter.
  miterClip('miter-clip'),

  /// A join that turns a corner in an arc.
  round('round');

  const LineJoin(this.id);

  /// The join as SVG spells it.
  final String id;
}
