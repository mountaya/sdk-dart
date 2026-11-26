import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'guidance_step.dart';

/// A followed route as the guidance reads it (`geo.navigation.prompts`): its
/// steps, the followed route's own, one for one and in the same order, each
/// with the prompts said along it.
///
/// Two are equal where every step is.
@immutable
final class GuidancePlan {
  /// The plan of [steps].
  const GuidancePlan({required this.steps});

  /// The route's steps, one for each of the followed route's.
  final List<GuidanceStep> steps;

  @override
  bool operator ==(Object other) =>
      other is GuidancePlan && geoEquals(other.steps, steps);

  @override
  int get hashCode => geoHash(steps);

  @override
  String toString() => 'GuidancePlan($steps)';
}
