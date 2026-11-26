import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'guidance_prompt.dart';
import 'navigation_instruction.dart';

/// One step of a followed route as the guidance reads it
/// (`geo.navigation.prompts`): how long it is, the maneuver that begins it, and
/// the prompts said along it before the maneuver that ends it, which is the
/// next step's.
///
/// A step of length also says the maneuvers of the steps of no length that
/// share its end, at its end, and the first step of length those of the steps
/// of no length that open the route, as it begins; a step of no length says
/// none where the route holds a step of length (`guidancePlanOf`).
///
/// Two are equal where every member is, each number as Geo compares one:
/// `NaN` the same as `NaN` and 0 another than -0.
@immutable
final class GuidanceStep {
  /// A step [meters] long, beginning with [instruction] and saying [prompts].
  const GuidanceStep({
    required this.meters,
    required this.instruction,
    required this.prompts,
  });

  /// The step's measured length, as Geo measures the route,
  /// `cumulativeMeters`.
  final double meters;

  /// The maneuver that begins the step, as `stepInstruction` says it.
  final NavigationInstruction instruction;

  /// The prompts said along the step, in the order a reader finds them due,
  /// the farthest from its end first.
  final List<GuidancePrompt> prompts;

  @override
  bool operator ==(Object other) =>
      other is GuidanceStep &&
      geoEquals(other.meters, meters) &&
      other.instruction == instruction &&
      geoEquals(other.prompts, prompts);

  @override
  int get hashCode =>
      Object.hash(geoHash(meters), instruction, geoHash(prompts));

  @override
  String toString() =>
      'GuidanceStep(meters: $meters, $instruction, prompts: $prompts)';
}
