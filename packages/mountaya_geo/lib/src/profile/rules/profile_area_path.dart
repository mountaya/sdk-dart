import '../contracts/elevation_domain.dart';
import '../contracts/elevation_series.dart';
import '../contracts/plot_close.dart';
import '../contracts/plot_command.dart';
import '../contracts/plot_line.dart';
import '../contracts/plot_move.dart';
import '../contracts/plot_point.dart';
import '../contracts/profile_range.dart';
import 'profile_polyline.dart';
import 'profile_x.dart';

/// The area filled under a profile's curve (`geo.profile.chart-path`): a move
/// to the first drawn sample's x at the bottom of the square, a line along
/// each sample of [profilePolyline], a line down to the bottom of the square
/// at the last drawn sample's x, and a close.
///
/// It is closed against the bottom of the square rather than the baseline, so
/// the fill reads as ground under the itinerary, and is empty where the curve
/// draws nothing.
List<PlotCommand> profileAreaPath(
  ElevationSeries series,
  ElevationDomain domain, [
  ProfileRange? window,
]) {
  final line = profilePolyline(series, domain, window);
  if (line.isEmpty) return const [];
  return [
    PlotMove(PlotPoint(x: line.first.x, y: profileViewBox)),
    for (final point in line) PlotLine(point),
    PlotLine(PlotPoint(x: line.last.x, y: profileViewBox)),
    const PlotClose(),
  ];
}
