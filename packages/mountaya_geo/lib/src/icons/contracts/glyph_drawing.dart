import '../../generated/artwork_drawings.dart';
import '../../geodesy/rules/geo_equals.dart';
import 'drawing_shadow.dart';
import 'painted_shape.dart';

/// One of Mountaya's own drawings, which no glyph set holds since each of its
/// shapes is painted on its own: the compass rose, whose needle keeps its
/// colour while its disc follows the scheme, the profile's marker, and the
/// watermark every map draws unless its organization holds white label.
///
/// [artwork] holds the drawings the contract's glyph table carries, by name.
/// A drawing is drawn from its path data and plain numbers, with no SVG
/// renderer: its shapes clipped to its box, over its [shadow] where it casts
/// one, the whole laid at its [opacity]. Two drawings are equal where every
/// member is.
final class GlyphDrawing {
  /// Creates the drawing of [shapes] in the box [viewBox], laid at [opacity]
  /// over [shadow].
  const GlyphDrawing({
    required this.viewBox,
    required this.shapes,
    this.opacity = 1,
    this.shadow,
  });

  /// Mountaya's own drawings the contract's glyph table carries, by the name it
  /// gives each.
  static const Map<String, GlyphDrawing> artwork = artworkDrawings;

  /// The box the shapes are drawn in, `[x, y, width, height]`.
  final List<double> viewBox;

  /// The drawing's shapes, in drawing order.
  final List<PaintedShape> shapes;

  /// How opaque the whole drawing, its shadow included, is laid over what it
  /// is drawn on, from 0 to 1.
  final double opacity;

  /// The shadow the drawing casts beneath its shapes, or `null` where it casts
  /// none of its own.
  final DrawingShadow? shadow;

  @override
  bool operator ==(Object other) =>
      other is GlyphDrawing &&
      geoEquals(other.viewBox, viewBox) &&
      geoEquals(other.shapes, shapes) &&
      geoEquals(other.opacity, opacity) &&
      other.shadow == shadow;

  @override
  int get hashCode =>
      Object.hash(geoHash(viewBox), geoHash(shapes), geoHash(opacity), shadow);

  @override
  String toString() =>
      'GlyphDrawing(viewBox: $viewBox, shapes: $shapes, opacity: $opacity, '
      'shadow: $shadow)';
}
