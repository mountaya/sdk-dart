import 'dart:typed_data';
import 'dart:ui' as ui show Gradient;

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/shape_path.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// One of Mountaya's own drawings of the contract's glyph table,
/// `GlyphDrawing.artwork[name]`, drawn from its path data and plain numbers,
/// with no SVG renderer, in a box [width] by [height] logical pixels: its
/// shapes clipped to its box, each filled with a colour, a token's colour
/// under the scheme in force or a linear gradient, over the drawing's own
/// drop shadow where it casts one, the whole laid at the drawing's opacity.
///
/// The paths are parsed once a drawing and kept, and nothing is painted
/// again until the drawing, the tokens or the scheme change, so a drawing
/// over a map costs no work a frame.
final class ArtworkDrawing extends StatelessWidget {
  /// The drawing [name] in a box [width] by [height].
  const ArtworkDrawing({
    super.key,
    required this.name,
    required this.width,
    required this.height,
  });

  /// The drawing's name in `GlyphDrawing.artwork`.
  final String name;

  /// The box's width, in logical pixels.
  final double width;

  /// The box's height, in logical pixels.
  final double height;

  @override
  Widget build(BuildContext context) {
    final drawing = GlyphDrawing.artwork[name];
    return SizedBox(
      width: width,
      height: height,
      child: drawing == null
          ? null
          : RepaintBoundary(
              child: CustomPaint(
                painter: _DrawingPainter(
                  drawing,
                  _figuresOf(drawing),
                  MountayaScope.tokensOf(context),
                  MountayaScope.schemeOf(context),
                ),
              ),
            ),
    );
  }
}

/// One shape of a drawing as a canvas draws it.
final class _Figure {
  const _Figure(this.path, this.transform, this.shape);

  final Path path;
  final Float64List? transform;
  final PaintedShape shape;
}

/// The figures of each drawing, parsed once.
final Expando<List<_Figure>> _parsed = Expando();

List<_Figure> _figuresOf(GlyphDrawing drawing) => _parsed[drawing] ??= [
  for (final shape in drawing.shapes)
    for (final parsed in parseGlyph(shape.markup))
      if (shapePath(parsed) case final path?)
        _Figure(
          path,
          svgTransform(parsed.attributes['transform'] ?? ''),
          shape,
        ),
];

final class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.drawing, this.figures, this.tokens, this.scheme);

  final GlyphDrawing drawing;
  final List<_Figure> figures;
  final ElementTokens tokens;
  final ThemeScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final box = drawing.viewBox;
    if (box.length != 4 || box[2] <= 0 || box[3] <= 0) return;
    final fit = size.width / box[2] < size.height / box[3]
        ? size.width / box[2]
        : size.height / box[3];
    final frame = Rect.fromLTWH(box[0], box[1], box[2], box[3]);
    canvas
      ..save()
      ..scale(fit)
      ..translate(-box[0], -box[1])
      ..clipRect(frame);
    // The whole drawing, its shadow included, is laid over what it is drawn
    // on at its opacity, never each shape at it.
    final layered = drawing.opacity < 1;
    if (layered) {
      canvas.saveLayer(
        frame,
        Paint()..color = Color.fromRGBO(0, 0, 0, drawing.opacity.clamp(0, 1)),
      );
    }
    if (drawing.shadow case final shadow?) _shadow(canvas, shadow);
    for (final figure in figures) {
      canvas.save();
      if (figure.transform case final transform?) canvas.transform(transform);
      if (figure.shape.fill case final fill?) {
        canvas.drawPath(
          figure.path,
          _paintOf(fill, figure.path)..style = PaintingStyle.fill,
        );
      }
      if ((figure.shape.stroke, figure.shape.strokeWidth) case (
        final stroke?,
        final width?,
      )) {
        canvas.drawPath(
          figure.path,
          _paintOf(stroke, figure.path)
            ..style = PaintingStyle.stroke
            ..strokeWidth = width,
        );
      }
      canvas.restore();
    }
    if (layered) canvas.restore();
    canvas.restore();
  }

  /// The drawing's silhouette offset by the shadow's `dx` and `dy` and
  /// blurred by a Gaussian of its standard deviation, in its colour, beneath
  /// the shapes.
  void _shadow(Canvas canvas, DrawingShadow shadow) {
    final silhouette = Path();
    for (final figure in figures) {
      final transform = figure.transform;
      silhouette.addPath(
        transform == null ? figure.path : figure.path.transform(transform),
        Offset.zero,
      );
    }
    final paint = Paint()
      ..isAntiAlias = true
      ..color = hexColor(shadow.color);
    if (shadow.blur > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blur);
    }
    canvas.drawPath(silhouette.shift(Offset(shadow.dx, shadow.dy)), paint);
  }

  /// The paint [paint] reads: the colour the drawing fixes, its token's under
  /// the scheme at its opacity, or its gradient, padded past either end as
  /// SVG pads one.
  Paint _paintOf(DrawingPaint paint, Path path) {
    final drawn = Paint()..isAntiAlias = true;
    if (paint.linear case final gradient?) {
      final from = gradient.from;
      final to = gradient.to;
      if (from.length == 2 && to.length == 2 && gradient.stops.length >= 2) {
        drawn.shader = ui.Gradient.linear(
          Offset(from[0], from[1]),
          Offset(to[0], to[1]),
          [for (final stop in gradient.stops) hexColor(stop.color)],
          [for (final stop in gradient.stops) stop.offset],
        );
      }
      return drawn;
    }
    if (paint.color case final color?) return drawn..color = hexColor(color);
    final token = paint.token == null
        ? null
        : tokens.colorNamed('${paint.token}');
    if (token == null) return drawn..color = const Color(0x00000000);
    final value = themeTokenValue(token, scheme);
    return drawn
      ..color = hexColor(
        HexColor(hex: value.hex, opacity: value.opacity * paint.opacity),
      );
  }

  @override
  bool shouldRepaint(_DrawingPainter oldDelegate) =>
      !identical(oldDelegate.drawing, drawing) ||
      !identical(oldDelegate.figures, figures) ||
      oldDelegate.tokens != tokens ||
      oldDelegate.scheme != scheme;
}
