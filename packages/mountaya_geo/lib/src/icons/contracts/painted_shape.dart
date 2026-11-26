import '../../geodesy/rules/geo_equals.dart';
import 'drawing_paint.dart';

/// One shape of a drawing: its markup and the paint it is drawn in.
///
/// Two are equal where every member is.
final class PaintedShape {
  /// Creates the shape of [markup], filled with [fill] and stroked with
  /// [stroke] at [strokeWidth] where each is given.
  const PaintedShape({
    required this.markup,
    this.fill,
    this.stroke,
    this.strokeWidth,
  });

  /// The shape's markup, read into shapes by `parseGlyph`.
  final String markup;

  /// What the shape is filled with, or `null` where it is not filled.
  final DrawingPaint? fill;

  /// What the shape is stroked with, or `null` where it is not stroked.
  final DrawingPaint? stroke;

  /// The width of the shape's stroke, in the units of the drawing's box, or
  /// `null` where it is not stroked.
  final double? strokeWidth;

  @override
  bool operator ==(Object other) =>
      other is PaintedShape &&
      other.markup == markup &&
      other.fill == fill &&
      other.stroke == stroke &&
      geoEquals(other.strokeWidth, strokeWidth);

  @override
  int get hashCode => Object.hash(markup, fill, stroke, geoHash(strokeWidth));

  @override
  String toString() =>
      'PaintedShape(markup: $markup, fill: $fill, stroke: $stroke, '
      'strokeWidth: $strokeWidth)';
}
