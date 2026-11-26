import 'dart:math' as math;

import '../contracts/guidance_plan.dart';
import '../contracts/guidance_prompt.dart';
import '../contracts/navigation_progress.dart';

/// How far short of its trigger a prompt already falls due, in meters
/// (`geo.navigation.prompts`), so a prompt read a little early is said rather
/// than missed between two positions.
const double promptSlackMeters = 5;

/// The prompt of [plan] due where the traveller stands
/// (`geo.navigation.prompts`), [progress] being where Geo reads them on the
/// route the plan lays out, or `null` before any position is read there;
/// `null` where none is due.
///
/// The step read is the one [progress] names, held within the plan, and the
/// first before any position, where the traveller stands at the route's
/// start; the distance read is what is left to that step's end, measured from
/// the traveller's foot on the route, and the whole step before any position.
/// A prompt is due where that distance less its trigger is
/// [promptSlackMeters] or less, and of the step's prompts due, the last wins:
/// the farther a prompt is from its step's end, the earlier it stands, so the
/// one nearest the maneuver is the one standing.
///
/// Which of the prompts due an engine says is the engine's: the device engine
/// says each once per route, and only while it is navigating.
GuidancePrompt? duePrompt(GuidancePlan plan, NavigationProgress? progress) {
  final steps = plan.steps;
  if (steps.isEmpty) return null;
  final step =
      steps[math.max(0, math.min(progress?.step ?? 0, steps.length - 1))];
  final left = progress?.toManeuver.distance ?? step.meters;
  for (final prompt in step.prompts.reversed) {
    if (left - prompt.meters <= promptSlackMeters) return prompt;
  }
  return null;
}
