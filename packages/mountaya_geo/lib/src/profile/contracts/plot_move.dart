import 'plot_command.dart';
import 'plot_point.dart';

/// The command that starts a path at [point].
final class PlotMove extends PlotCommand {
  /// A move to [point].
  const PlotMove(this.point);

  /// Where the path starts.
  final PlotPoint point;

  @override
  bool operator ==(Object other) => other is PlotMove && other.point == point;

  @override
  int get hashCode => Object.hash('M', point);

  @override
  String toString() => 'PlotMove($point)';
}
