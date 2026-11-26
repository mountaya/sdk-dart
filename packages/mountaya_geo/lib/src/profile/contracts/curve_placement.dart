import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'curve_cutoff.dart';
import 'curve_divider.dart';
import 'curve_pin.dart';

/// An itinerary's places as its profile draws them, each pass within the
/// window once (`geo.profile.curve-placement`): the pins on the curve, the
/// names under the distance axis and the cut-off marks, each in itinerary
/// order, read once so the pins, the names and the drop lines agree.
///
/// Two are equal where they hold the same pins, dividers and cut-offs, in the
/// same order.
@immutable
final class CurvePlacement {
  /// The placement of [pins], [dividers] and [cutoffs].
  const CurvePlacement({
    required this.pins,
    required this.dividers,
    required this.cutoffs,
  });

  /// The passes pinned on the curve.
  final List<CurvePin> pins;

  /// The passes that divide the itinerary, named under its axis.
  final List<CurveDivider> dividers;

  /// The passes that publish a cut-off.
  final List<CurveCutoff> cutoffs;

  @override
  bool operator ==(Object other) =>
      other is CurvePlacement &&
      geoEquals(other.pins, pins) &&
      geoEquals(other.dividers, dividers) &&
      geoEquals(other.cutoffs, cutoffs);

  @override
  int get hashCode =>
      Object.hash(geoHash(pins), geoHash(dividers), geoHash(cutoffs));

  @override
  String toString() =>
      'CurvePlacement(pins: $pins, dividers: $dividers, cutoffs: $cutoffs)';
}
