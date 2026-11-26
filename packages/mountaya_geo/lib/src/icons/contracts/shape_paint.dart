import '../../geodesy/rules/geo_equals.dart';
import 'fill_rule.dart';
import 'line_cap.dart';
import 'line_join.dart';

/// How one shape of a glyph is drawn, as `glyphPaint` answers it: whether its
/// inside is filled and its outline stroked, each in the current colour, the
/// colour the surface draws its glyph in, and how a stroke is drawn.
///
/// Two are equal where every member is, the numbers compared as every Geo
/// value compares them.
final class ShapePaint {
  /// Creates the paint of one shape.
  const ShapePaint({
    required this.isFilled,
    required this.isStroked,
    required this.strokeWidth,
    required this.lineCap,
    required this.lineJoin,
    required this.miterLimit,
    required this.fillRule,
  });

  /// Whether the shape's inside is filled in the current colour.
  final bool isFilled;

  /// Whether the shape's outline is stroked in the current colour.
  final bool isStroked;

  /// The stroke's width, in units of the set's box.
  final double strokeWidth;

  /// How each end of a stroked line is drawn.
  final LineCap lineCap;

  /// How a stroked line turns a corner.
  final LineJoin lineJoin;

  /// How far a miter may reach, in stroke widths, before the corner is drawn
  /// bevelled instead.
  final double miterLimit;

  /// How a fill reads which parts of the shape are inside it.
  final FillRule fillRule;

  @override
  bool operator ==(Object other) =>
      other is ShapePaint &&
      other.isFilled == isFilled &&
      other.isStroked == isStroked &&
      geoEquals(other.strokeWidth, strokeWidth) &&
      other.lineCap == lineCap &&
      other.lineJoin == lineJoin &&
      geoEquals(other.miterLimit, miterLimit) &&
      other.fillRule == fillRule;

  @override
  int get hashCode => Object.hash(
    isFilled,
    isStroked,
    geoHash(strokeWidth),
    lineCap,
    lineJoin,
    geoHash(miterLimit),
    fillRule,
  );

  @override
  String toString() =>
      'ShapePaint(isFilled: $isFilled, isStroked: $isStroked, '
      'strokeWidth: $strokeWidth, lineCap: ${lineCap.id}, '
      'lineJoin: ${lineJoin.id}, miterLimit: $miterLimit, '
      'fillRule: ${fillRule.id})';
}
