import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/shape_path.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// The name of the contract's compass rose among its drawings.
const String _roseName = 'compass-rose';

/// Mountaya's compass rose, the contract's `compass-rose` drawing, in a square
/// [size] wide: its disc and its letter in the tokens the drawing names under
/// the scheme in force, its needle in the colour the drawing fixes, turned
/// against [bearing] so it keeps pointing north.
///
/// A bearing of 90 turns the map clockwise, so the rose turns anticlockwise.
/// Assistive technologies read it as nothing: the control it stands in names
/// itself.
final class CompassRose extends StatelessWidget {
  /// The rose turned against [bearing], in degrees.
  const CompassRose({super.key, required this.bearing, this.size = 30});

  /// The camera's bearing, in degrees clockwise from north.
  final double bearing;

  /// The side of the rose's square, in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final drawing = GlyphDrawing.artwork[_roseName];
    if (drawing == null) return SizedBox.square(dimension: size);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -(bearing.isFinite ? bearing : 0) * 3.141592653589793 / 180,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RosePainter(_figuresOf(drawing), tokens, scheme),
          ),
        ),
      ),
    );
  }
}

/// One shape of the rose as a canvas draws it.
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

final class _RosePainter extends CustomPainter {
  const _RosePainter(this.figures, this.tokens, this.scheme);

  final List<_Figure> figures;
  final ElementTokens tokens;
  final ThemeScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final drawing = GlyphDrawing.artwork[_roseName];
    if (drawing == null) return;
    final box = drawing.viewBox;
    if (box.length != 4 || box[2] <= 0 || box[3] <= 0) return;
    final fit = size.width / box[2] < size.height / box[3]
        ? size.width / box[2]
        : size.height / box[3];
    canvas
      ..save()
      ..scale(fit)
      ..translate(-box[0], -box[1]);
    for (final figure in figures) {
      canvas.save();
      if (figure.transform case final transform?) canvas.transform(transform);
      if (figure.shape.fill case final fill?) {
        canvas.drawPath(
          figure.path,
          Paint()
            ..style = PaintingStyle.fill
            ..isAntiAlias = true
            ..color = _colorOf(fill),
        );
      }
      if ((figure.shape.stroke, figure.shape.strokeWidth) case (
        final stroke?,
        final width?,
      )) {
        canvas.drawPath(
          figure.path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..isAntiAlias = true
            ..color = _colorOf(stroke),
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  /// The colour [paint] reads: the one the drawing fixes, or its token's
  /// under the scheme, at the paint's opacity.
  Color _colorOf(DrawingPaint paint) {
    if (paint.color case final color?) return hexColor(color);
    final token = paint.token == null
        ? null
        : tokens.colorNamed('${paint.token}');
    if (token == null) return const Color(0x00000000);
    final value = themeTokenValue(token, scheme);
    return hexColor(
      HexColor(hex: value.hex, opacity: value.opacity * paint.opacity),
    );
  }

  @override
  bool shouldRepaint(_RosePainter oldDelegate) =>
      !identical(oldDelegate.figures, figures) ||
      oldDelegate.tokens != tokens ||
      oldDelegate.scheme != scheme;
}
