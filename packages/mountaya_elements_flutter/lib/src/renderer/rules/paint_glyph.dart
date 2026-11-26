import 'dart:typed_data';
import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart';

import 'shape_path.dart';

/// Paints the glyph [name] of [set] on [canvas], its set's box scaled to a square [size] wide
/// with its corner at the origin, in [color], and answers whether it drew anything.
///
/// The markup is read through Geo's `parseGlyph`, never drawn as it was handed over, so a set
/// built from a source its host does not control draws no element and no attribute the glyph's
/// allowlist does not keep. Each shape is painted as `glyphPaint` paints it: a stroke set strokes
/// each shape at its width with round ends, a fill set fills each, and a shape's own fill, stroke,
/// cap, join and miter limit replace the set's for it alone. A glyph's shapes are parsed once per
/// set and kept for every later paint.
bool paintGlyph(
  Canvas canvas,
  String name,
  GlyphSet set, {
  required double size,
  required Color color,
}) {
  final figures = _figuresOf(name, set);
  if (figures.isEmpty) return false;
  canvas
    ..save()
    ..scale(size / set.viewBox);
  for (final figure in figures) {
    canvas.save();
    if (figure.transform case final transform?) canvas.transform(transform);
    final paint = figure.paint;
    if (paint.isFilled) {
      canvas.drawPath(
        figure.path,
        Paint()
          ..style = PaintingStyle.fill
          ..color = color,
      );
    }
    if (paint.isStroked) {
      canvas.drawPath(
        figure.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = paint.strokeWidth
          ..strokeCap = switch (paint.lineCap) {
            LineCap.butt => StrokeCap.butt,
            LineCap.round => StrokeCap.round,
            LineCap.square => StrokeCap.square,
          }
          // `arcs` and `miter-clip`, which Skia draws neither of, are drawn as a miter, as SVG
          // asks a renderer that draws neither to.
          ..strokeJoin = switch (paint.lineJoin) {
            LineJoin.arcs ||
            LineJoin.miter ||
            LineJoin.miterClip => StrokeJoin.miter,
            LineJoin.bevel => StrokeJoin.bevel,
            LineJoin.round => StrokeJoin.round,
          }
          ..strokeMiterLimit = paint.miterLimit,
      );
    }
    canvas.restore();
  }
  canvas.restore();
  return true;
}

/// Whether the glyph [name] of [set] draws anything: `false` for a glyph the set does not hold or
/// whose markup draws no shape, which a widget gives no room.
bool glyphDraws(String name, GlyphSet set) => _figuresOf(name, set).isNotEmpty;

/// One shape of a glyph as a canvas draws it: its outline, its own transform, and its paint.
final class _Figure {
  const _Figure(this.path, this.transform, this.paint);

  final Path path;
  final Float64List? transform;
  final ShapePaint paint;
}

/// The figures parsed so far, by set and then by glyph name.
///
/// A set is keyed by identity, since its structural hash reads every glyph's markup.
final Expando<Map<String, List<_Figure>>> _parsed = Expando();

/// The figures of the glyph [name] of [set], in drawing order, parsed on first use.
List<_Figure> _figuresOf(String name, GlyphSet set) {
  final bySet = _parsed[set] ??= <String, List<_Figure>>{};
  return bySet[name] ??= _parse(name, set);
}

List<_Figure> _parse(String name, GlyphSet set) {
  final markup = set.markup[name];
  if (markup == null) return const [];
  return [
    for (final shape in parseGlyph(markup))
      if (shapePath(shape) case final path?)
        _figure(path, shape, glyphPaint(shape, set)),
  ];
}

_Figure _figure(Path path, GlyphShape shape, ShapePaint paint) {
  path.fillType = paint.fillRule == FillRule.evenOdd
      ? PathFillType.evenOdd
      : PathFillType.nonZero;
  return _Figure(
    path,
    svgTransform(shape.attributes['transform'] ?? ''),
    paint,
  );
}
