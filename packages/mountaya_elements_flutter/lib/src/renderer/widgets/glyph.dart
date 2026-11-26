import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/paint_glyph.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// One glyph of a set, drawn: a control's role from the scope's control set, or any glyph of
/// the set it is handed.
///
/// ```dart
/// Row(children: [Glyph(name: 'zoom-in'), Text('Zoom in')])
/// Glyph(name: 'hut', set: GlyphSet.marker, size: 16, label: 'Refuge')
/// ```
///
/// The glyph's markup is read into shapes by Geo, never drawn as it was handed over, and each
/// shape is painted as its set paints it: a stroke set strokes each shape at its width with round
/// ends, a fill set fills each, and a shape's own fill, stroke, cap, join and miter limit replace
/// the set's for it alone. A glyph is parsed once per set and kept, so a list of rows drawing the
/// same glyph parses it once.
///
/// A glyph the set does not hold, or whose markup draws nothing, is drawn as nothing and takes no
/// room, as a control draws a glyph its set cannot. It is 16 logical pixels across unless it is
/// given a [size], as both native SDKs draw one. The glyph is hidden from assistive technologies
/// unless it is given a [label], for the glyph that is the control rather than one beside a label
/// of its own, as `PanelControl` and both native SDKs name it.
final class Glyph extends StatelessWidget {
  /// A glyph drawing [name] of [set] in a square [size] logical pixels wide.
  const Glyph({
    super.key,
    required this.name,
    this.set,
    this.size = 16,
    this.color,
    this.label,
  });

  /// The glyph's name in its set, `zoom-in`.
  final String name;

  /// The set the glyph is drawn from: the control set of the [MountayaScope] scope in force
  /// where `null`, which is [GlyphSet.control] where no scope states another.
  final GlyphSet? set;

  /// The side of the square the glyph is drawn in, its set's box scaled to it.
  final double size;

  /// The colour the glyph's current colour is: the scope's `control-fg` token where `null`.
  final Color? color;

  /// What assistive technologies read the glyph as, or `null` to hide it from them.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final drawn = set ?? MountayaScope.of(context).controlGlyphs;
    if (!glyphDraws(name, drawn)) return const SizedBox.shrink();
    final painted =
        color ??
        tokenColor(
          MountayaScope.tokensOf(context).controlFg,
          MountayaScope.schemeOf(context),
        );
    final glyph = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GlyphPainter(name: name, set: drawn, color: painted),
      ),
    );
    if (label case final read?) {
      return Semantics(
        label: read,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        image: true,
        excludeSemantics: true,
        child: glyph,
      );
    }
    return ExcludeSemantics(child: glyph);
  }
}

final class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.name,
    required this.set,
    required this.color,
  });

  final String name;
  final GlyphSet set;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintGlyph(canvas, name, set, size: size.shortestSide, color: color);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.name != name ||
      !identical(oldDelegate.set, set) ||
      oldDelegate.color != color;
}
