import '../../style/rules/ascii_lowercase.dart';
import '../../style/rules/trim_white_space.dart';
import '../contracts/fill_rule.dart';
import '../contracts/glyph_set.dart';
import '../contracts/glyph_set_paint.dart';
import '../contracts/glyph_shape.dart';
import '../contracts/line_cap.dart';
import '../contracts/line_join.dart';
import '../contracts/shape_paint.dart';
import 'kept_glyph_value.dart';

/// The miter limit a shape that states none is drawn with: SVG's own, 4.
///
/// A platform's drawing API may default to another, CoreGraphics' to 10, so a
/// renderer states it rather than inheriting its platform's.
const double _glyphMiterLimit = 4;

/// How [shape], one shape of a glyph of [set], is drawn
/// (`geo.icons.glyph-paint`).
///
/// A fill set fills each shape in the current colour and strokes none; a stroke
/// set strokes each shape in the current colour and fills none. Either draws a
/// stroke at the set's width, with round caps and joins, at SVG's miter limit
/// of 4, and fills by the non-zero rule. What the shape states of its own
/// replaces the set's for that shape alone: its `fill` and its `stroke`,
/// `currentColor` or `none`, its `stroke-linecap`, its `stroke-linejoin`, its
/// `stroke-miterlimit` and its `fill-rule`, each read without regard to letter
/// case. A value `parseGlyph` would drop is no statement, whoever built the
/// shape, and a shape never states a width: the width is the set's. So a fill
/// set strokes a shape that asks for a stroke of its own at the set's width
/// with round ends, and a stroke set strokes a dot that fills itself around its
/// edge as well, unless the dot states a stroke of `none`.
///
/// A shape that states nothing answers the set's own paint, which a renderer
/// may state once on whatever holds every shape of the glyph.
ShapePaint glyphPaint(GlyphShape shape, GlyphSet set) {
  final fills = set.paint == GlyphSetPaint.fill;

  // What the shape states of its own, as the parse keeps it, its letters
  // folded.
  String? stated(String name) {
    final written = shape.attributes[name];
    if (written == null) return null;
    final kept = keptGlyphValue(name, written);
    return kept == null ? null : asciiLowercase(kept);
  }

  final fill = stated('fill');
  final stroke = stated('stroke');
  final cap = stated('stroke-linecap');
  final join = stated('stroke-linejoin');
  final limit = stated('stroke-miterlimit');
  final rule = switch (shape.attributes['fill-rule']) {
    final String written => asciiLowercase(trimWhiteSpace(written)),
    null => null,
  };
  return ShapePaint(
    isFilled: fill == null ? fills : fill != 'none',
    isStroked: stroke == null ? !fills : stroke != 'none',
    strokeWidth: set.strokeWidth,
    lineCap: _named(LineCap.values, cap, (value) => value.id) ?? LineCap.round,
    lineJoin:
        _named(LineJoin.values, join, (value) => value.id) ?? LineJoin.round,
    miterLimit: limit == null ? _glyphMiterLimit : plainNumberValue(limit),
    fillRule: rule == FillRule.evenOdd.id ? FillRule.evenOdd : FillRule.nonZero,
  );
}

/// The member of [values] whose [id] is [written], or `null` where none is.
Value? _named<Value>(
  List<Value> values,
  String? written,
  String Function(Value value) id,
) {
  if (written == null) return null;
  for (final value in values) {
    if (id(value) == written) return value;
  }
  return null;
}
