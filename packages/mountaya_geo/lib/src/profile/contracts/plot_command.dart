import 'package:meta/meta.dart';

/// One command of a path drawn in a profile's plot, in the order a renderer
/// draws them (`geo.profile.chart-path`): the area under a profile's curve is
/// a `PlotMove`, the `PlotLine`s along the curve and down to the bottom of the
/// plot, and a `PlotClose`.
///
/// The family is the three commands and no other, each in a file of its own;
/// two are equal where they are one command to the same point.
@immutable
abstract base class PlotCommand {
  /// The constructor each kind of the family calls.
  const PlotCommand();
}
