import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../engines/sparkline_curve.dart';
import '../rules/data_color.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// An itinerary's whole curve drawn small, the stretch [lit] drawn over it in [color], the
/// accent where it names none: the shape of a leg, or of the stretch reaching a place, within the
/// itinerary a table row belongs to.
///
/// ```dart
/// SizedBox(
///   width: 96,
///   height: 24,
///   child: ItinerarySparkline(series: series, lit: ProfileRange(1200, 3400)),
/// )
/// ```
///
/// The whole curve is drawn in the scope's `table-spark-base` token and the lit stretch in the
/// colour, each read on the profile's own scale, so a sparkline and the chart beside it draw one
/// line. It fills the box it is given, 24 logical pixels high where its height is unbounded, and is
/// hidden from assistive technologies, the row it stands in stating its figures.
///
/// It paints on a layer of its own, so a row drawn again around it repaints nothing of it, and its
/// curve is built once per series and shared by every sparkline drawing that series
/// (`SparklineCurve`), never once per paint.
final class ItinerarySparkline extends StatelessWidget {
  /// The sparkline of [series], the stretch [lit] drawn over it in [color].
  const ItinerarySparkline({
    super.key,
    required this.series,
    this.lit,
    this.color,
  });

  /// The itinerary's series, as Geo's `buildElevationSeries` reads it.
  final ElevationSeries series;

  /// The stretch drawn over the curve, or `null` for none.
  final ProfileRange? lit;

  /// The lit stretch's colour, `#rrggbb`, the scope's accent where `null`.
  final String? color;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final shade = dataColor(color) ?? tokenColor(tokens.accent, scheme);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          width: constraints.hasBoundedWidth ? constraints.maxWidth : 96,
          height: constraints.hasBoundedHeight ? constraints.maxHeight : 24,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SparklinePainter(
                series: series,
                lit: lit,
                base: tokenColor(tokens.tableSparkBase, scheme),
                shade: shade,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.series,
    required this.lit,
    required this.base,
    required this.shade,
  });

  final ElevationSeries series;
  final ProfileRange? lit;
  final Color base;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    if (!series.hasElevation) return;
    final (:area, :line) = SparklineCurve.of(series).scaled(size);
    canvas.drawPath(area, Paint()..color = base);
    final lit = this.lit;
    if (lit == null) return;
    final total = series.totalDistance;
    final start = profileX(lit.from, total) / profileViewBox * size.width;
    final end = profileX(lit.to, total) / profileViewBox * size.width;
    if (end <= start) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(start, 0, end, size.height))
      ..drawPath(area, Paint()..color = shade.withValues(alpha: 0.35))
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = shade,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      !identical(oldDelegate.series, series) ||
      oldDelegate.lit != lit ||
      oldDelegate.base != base ||
      oldDelegate.shade != shade;
}
