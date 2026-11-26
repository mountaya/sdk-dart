import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'navigation_remainder.dart';

/// Where a traveller stands on the route they follow, and what is left of it,
/// to the next maneuver and to the arrival (`geo.navigation.progress`): every
/// number a reader is told about a navigation, the same in every SDK for the
/// same route and position.
///
/// Two are equal where every member is, each figure as the same number, `NaN`
/// the same as `NaN` and 0 another than -0.
@immutable
final class NavigationProgress {
  /// A traveller [along] meters into the route, in the step at [step], with
  /// what is left [toManeuver] and [toArrival].
  const NavigationProgress({
    required this.along,
    required this.step,
    required this.next,
    required this.toManeuver,
    required this.toArrival,
  });

  /// How far along the route the traveller stands, in meters from its first
  /// vertex.
  final double along;

  /// The index of the step the traveller is in, into the followed route's
  /// steps.
  final int step;

  /// The index of the step after it, whose maneuver is the next, or `null`
  /// after the last.
  final int? next;

  /// What is left to the end of the current step, where the next maneuver is.
  final NavigationRemainder toManeuver;

  /// What is left to the end of the route.
  final NavigationRemainder toArrival;

  @override
  bool operator ==(Object other) =>
      other is NavigationProgress &&
      geoEquals(other.along, along) &&
      other.step == step &&
      other.next == next &&
      other.toManeuver == toManeuver &&
      other.toArrival == toArrival;

  @override
  int get hashCode =>
      Object.hash(geoHash(along), step, next, toManeuver, toArrival);

  @override
  String toString() =>
      'NavigationProgress(along: $along, step: $step, next: $next, '
      'toManeuver: $toManeuver, toArrival: $toArrival)';
}
