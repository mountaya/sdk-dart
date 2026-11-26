import 'plot_command.dart';

/// The command that draws a path back to where it started.
final class PlotClose extends PlotCommand {
  /// The command closing the path it ends.
  const PlotClose();

  @override
  bool operator ==(Object other) => other is PlotClose;

  @override
  int get hashCode => 'Z'.hashCode;

  @override
  String toString() => 'PlotClose()';
}
