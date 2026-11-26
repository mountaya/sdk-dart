import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart' show LineCap;

import '../../map/contracts/stripe_pattern.dart';
import 'paint_marker_pin.dart';

/// Paints [pattern], the square tile a restricted stretch is striped with,
/// on [canvas], its top left corner at the origin and one of its logical
/// pixels one unit (`map.icons.stripe-pattern`): the tile filled with its
/// ground, where it states one, and each stripe stroked over it at its width
/// in its colour, each end drawn as the pattern says, clipped to the tile so
/// the halves past its edges complete the stripes of its neighbours.
void paintStripePattern(Canvas canvas, StripePattern pattern) {
  final tile = Rect.fromLTWH(0, 0, pattern.size, pattern.size);
  canvas
    ..save()
    ..clipRect(tile);
  if (pattern.ground case final ground?) {
    if (cssHexColor(ground) case final color?) {
      canvas.drawRect(tile, Paint()..color = color);
    }
  }
  final stripe = cssHexColor(pattern.color);
  if (stripe != null) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pattern.width
      ..color = stripe
      ..isAntiAlias = true
      ..strokeCap = switch (pattern.lineCap) {
        LineCap.butt => StrokeCap.butt,
        LineCap.round => StrokeCap.round,
        LineCap.square => StrokeCap.square,
      };
    for (final segment in pattern.segments) {
      if (segment.length < 2 ||
          segment[0].length < 2 ||
          segment[1].length < 2) {
        continue;
      }
      canvas.drawLine(
        Offset(segment[0][0], segment[0][1]),
        Offset(segment[1][0], segment[1][1]),
        paint,
      );
    }
  }
  canvas.restore();
}
