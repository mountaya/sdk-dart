import 'plot_command.dart';
import 'plot_point.dart';

/// The command that draws a straight line to [point].
final class PlotLine extends PlotCommand {
  /// A line to [point].
  const PlotLine(this.point);

  /// Where the line ends.
  final PlotPoint point;

  @override
  bool operator ==(Object other) => other is PlotLine && other.point == point;

  @override
  int get hashCode => Object.hash('L', point);

  @override
  String toString() => 'PlotLine($point)';
}
