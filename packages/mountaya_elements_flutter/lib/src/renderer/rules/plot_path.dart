import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart';

/// A path drawn in a profile's 100-unit square, [commands] as Geo's `profileAreaPath` answers
/// them, scaled into a box of [size]: each command's point stretched across its width and down
/// its height, as a chart stretches its square.
Path plotPath(List<PlotCommand> commands, Size size) {
  final path = Path();
  for (final command in commands) {
    switch (command) {
      case PlotMove(:final point):
        final at = plotOffset(point, size);
        path.moveTo(at.dx, at.dy);
      case PlotLine(:final point):
        final at = plotOffset(point, size);
        path.lineTo(at.dx, at.dy);
      case PlotClose():
        path.close();
    }
  }
  return path;
}

/// A line through [points] of a profile's square, as Geo's `profilePolyline` answers them, scaled
/// into a box of [size], empty for no point.
Path plotLine(List<PlotPoint> points, Size size) {
  final path = Path();
  if (points.isEmpty) return path;
  final first = plotOffset(points.first, size);
  path.moveTo(first.dx, first.dy);
  for (final point in points.skip(1)) {
    final at = plotOffset(point, size);
    path.lineTo(at.dx, at.dy);
  }
  return path;
}

/// Where [point] of a profile's square stands in a box of [size].
Offset plotOffset(PlotPoint point, Size size) => Offset(
  point.x / profileViewBox * size.width,
  point.y / profileViewBox * size.height,
);
