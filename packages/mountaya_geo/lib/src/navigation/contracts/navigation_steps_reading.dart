import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'navigation_step.dart';

/// A route's step list as it was read from its surface: the steps, and
/// whether the list was refused for not tiling the route's geometry
/// (`geo.navigation.steps`).
///
/// A refused list reads as no steps, never as a repair of them, and the route
/// is followed as one with none. Two are equal where both members are, the
/// steps compared one by one.
@immutable
final class NavigationStepsReading {
  /// A reading of [steps], [refused] or not.
  const NavigationStepsReading({required this.refused, required this.steps});

  /// Whether the list was refused, its ranges not covering the geometry once
  /// in travel order.
  final bool refused;

  /// The steps in the one vocabulary, in travel order: empty where there were
  /// none or the list was refused.
  final List<NavigationStep> steps;

  @override
  bool operator ==(Object other) =>
      other is NavigationStepsReading &&
      other.refused == refused &&
      geoEquals(other.steps, steps);

  @override
  int get hashCode => Object.hash(refused, geoHash(steps));

  @override
  String toString() =>
      'NavigationStepsReading(refused: $refused, steps: $steps)';
}
