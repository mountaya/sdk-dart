import 'dart:math' as math;

import '../contracts/elevation_domain.dart';
import '../contracts/elevation_series.dart';
import '../contracts/profile_range.dart';
import 'altitude_band.dart';
import 'extent_domain.dart';

/// The elevation range [series] is drawn against (`geo.profile.domain`),
/// anchored on the itinerary's own extent rather than on sea level, since the
/// shape of a climb is what a profile is read for: a ridge between 2,400 m and
/// 2,600 m is a ridge, not a flat line four fifths of the way up an empty
/// chart.
///
/// With no [window] it frames the series' stated extent, `minElevation` to
/// `maxElevation`. A window, its two ends in either order, frames the stretch
/// it holds: the lowest and the highest the curve stands between the window's
/// ends, read at each end on the line between the two samples either side of
/// it and at every sample between them. A window that holds the whole curve is
/// no zoom and frames the stated extent, since the samples are thinned and the
/// extent is not; and so does a window the samples do not reach, so the frame
/// keeps its scale with no curve in it. The extent is then widened and rounded
/// by `extentDomain`.
ElevationDomain profileDomain(ElevationSeries series, [ProfileRange? window]) {
  final (min, max) = _windowedExtent(series, window);
  return extentDomain(min, max);
}

/// The elevation range of [series] over [window], the stated extent where the
/// window frames the whole series or none of it.
(double?, double?) _windowedExtent(
  ElevationSeries series,
  ProfileRange? window,
) {
  final whole = (series.minElevation, series.maxElevation);
  final points = series.points;
  if (window == null || points.isEmpty) return whole;
  final from = math.min(window.from, window.to);
  final to = math.max(window.from, window.to);
  if (from <= points.first.distance && to >= points.last.distance) return whole;
  final band = altitudeBand(points, from, to);
  if (band == null) return whole;
  return (band.$1, band.$2);
}
