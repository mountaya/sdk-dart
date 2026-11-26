import 'dart:math' as math;

import '../contracts/elevation_domain.dart';
import '../contracts/elevation_point.dart';
import '../contracts/elevation_series.dart';
import '../contracts/plot_point.dart';
import '../contracts/profile_range.dart';
import 'profile_x.dart';
import 'profile_y.dart';

/// The line a profile's curve is drawn as (`geo.profile.chart-path`): the
/// samples of [series] joined in the order the series holds them, each where
/// `profileX` and [profileY] draw it against [domain].
///
/// A [window], its two ends in either order, draws the samples within it and
/// the one just outside each end, where there is one, at the x the window
/// places them unclamped, so the line leaves the frame at the ground's own
/// slope rather than standing upright against its edges; a renderer clips what
/// runs past the frame. A window no sample reaches draws nothing, and so does
/// a series with no sample.
List<PlotPoint> profilePolyline(
  ElevationSeries series,
  ElevationDomain domain, [
  ProfileRange? window,
]) {
  final span = orderedWindow(window, series.totalDistance);
  return [
    for (final sample in drawnSamples(series.points, window))
      PlotPoint(
        x: projectX(sample.distance, span),
        y: profileY(sample.elevation, domain),
      ),
  ];
}

/// The samples a curve drawn over [window] draws: every one with no window,
/// else those the window holds and the one just outside each end, and none
/// where no sample stands at or past the window's start.
List<ElevationPoint> drawnSamples(
  List<ElevationPoint> points,
  ProfileRange? window,
) {
  if (window == null) return points;
  final from = math.min(window.from, window.to);
  final to = math.max(window.from, window.to);
  var first = points.indexWhere((point) => point.distance >= from);
  if (first < 0) return const [];
  var last = points.length - 1;
  while (last > first && points[last].distance > to) {
    last -= 1;
  }
  first = math.max(0, first - 1);
  last = math.min(points.length - 1, last + 1);
  return points.sublist(first, last + 1);
}
