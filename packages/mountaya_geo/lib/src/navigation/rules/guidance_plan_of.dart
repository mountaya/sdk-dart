import 'dart:math' as math;

import '../contracts/followed_route.dart';
import '../contracts/guidance_plan.dart';
import '../contracts/guidance_prompt.dart';
import '../contracts/guidance_step.dart';
import '../contracts/navigation_instruction.dart';
import 'step_instruction.dart';

/// How far before a maneuver its prompt is said, in meters
/// (`geo.navigation.prompts`): about half a minute ahead at a walker's pace,
/// and ten seconds at a cyclist's.
///
/// A step shorter than that says the maneuver that ends it as the traveller
/// enters it.
const double promptMeters = 50;

/// Lays a followed [route] out as an engine that speaks announces it
/// (`geo.navigation.prompts`), or answers `null` where no vertex of its line
/// names a place, which leaves nothing to guide.
///
/// Each step is the followed route's own, its length read from the lengths
/// the route was measured with once, `FollowedRoute.measured`, so a step's
/// length is the one the traveller is told and the line is never measured
/// again. The prompts announce each maneuver from the step that leads to it,
/// [promptMeters] before its end or as the step begins where it is shorter,
/// and the first step announces its own departure as it begins, ahead of the
/// maneuver that ends it. The last step leads to no maneuver, and announces
/// none.
///
/// A step of no length, two maneuvers on one vertex, is not where a traveller
/// stands on the route, so the prompts laid out on it would never fall due;
/// they move, and a step of no length keeps none, where the route holds a step
/// of length:
///
/// - Where an earlier step has length, they move to the nearest one, after its
///   own prompts and after any moved there before them, each due as that step
///   ends, its trigger 0, at the vertex the maneuvers share.
/// - Where none does, steps of no length opening the route, the departure is
///   dropped, since it covers no ground, and the rest move to the first step
///   of length, before its own prompts in travel order, each due as that step
///   begins, its trigger the step's length.
/// - A route with no step of length, a route of one vertex, keeps its prompts
///   where they are.
///
/// The prompts are then numbered from 0 in travel order. Since the last prompt
/// of a step due wins and each is said once, two maneuvers on one vertex are
/// both said, in order: the first [promptMeters] out, or as its step begins
/// where the step is shorter, and the second at the vertex. Of three or more
/// on one vertex, the first and the last are said, and those between are not.
/// Where steps of no length open the route, the departure is not said, and of
/// the maneuvers on the opening vertex the last is said as the walk begins on
/// the first step of length, and those before it are not; where that step is
/// short enough for the maneuver that ends it to be due as it begins too, that
/// maneuver is said there instead.
GuidancePlan? guidancePlanOf(FollowedRoute route) {
  if (!route.line.any(_namesPlace)) return null;
  final measured = route.measured;
  final steps = route.steps;
  final lengths = [
    for (final step in steps) measured[step.toIndex] - measured[step.fromIndex],
  ];
  final instructions = [for (final step in steps) stepInstruction(step)];
  // Each step's prompts as they are laid out where every step has length: the
  // departure on the first step, and on each step but the last the maneuver
  // that ends it.
  final laid = <List<_Laid>>[
    for (var index = 0; index < steps.length; index += 1)
      [
        if (index == 0)
          (
            instruction: instructions[index],
            meters: lengths[index],
            departure: true,
          ),
        if (index + 1 < steps.length)
          (
            instruction: instructions[index + 1],
            meters: math.min(promptMeters, lengths[index]),
            departure: false,
          ),
      ],
  ];
  final firstLong = lengths.indexWhere(_hasLength);
  // A route with no step of length keeps its prompts where they are laid.
  final placed = firstLong < 0 ? laid : _moved(laid, lengths, firstLong);
  var nextPrompt = 0;
  return GuidancePlan(
    steps: List.unmodifiable([
      for (var index = 0; index < steps.length; index += 1)
        GuidanceStep(
          meters: lengths[index],
          instruction: instructions[index],
          prompts: List.unmodifiable([
            for (final prompt in placed[index])
              GuidancePrompt(
                id: nextPrompt++,
                instruction: prompt.instruction,
                meters: prompt.meters,
              ),
          ]),
        ),
    ]),
  );
}

/// A prompt as it is laid out, before it is numbered: the instruction said,
/// its trigger, and whether it is the route's departure.
typedef _Laid = ({
  NavigationInstruction instruction,
  double meters,
  bool departure,
});

/// [laid] with the prompts of each step of no length moved where they fall
/// due, [firstLong] being the first step of length of the steps measuring
/// [lengths]: those of a step after a step of length to the nearest such step
/// before it, after its own, due as it ends; and those of the steps opening
/// the route to [firstLong], before its own and in travel order, due as it
/// begins, the departure dropped.
List<List<_Laid>> _moved(
  List<List<_Laid>> laid,
  List<double> lengths,
  int firstLong,
) {
  final placed = [for (final _ in laid) <_Laid>[]];
  var lastLong = -1;
  for (var index = 0; index < laid.length; index += 1) {
    if (_hasLength(lengths[index])) {
      lastLong = index;
      placed[index].addAll(laid[index]);
    } else if (lastLong >= 0) {
      placed[lastLong].addAll([
        for (final prompt in laid[index])
          (instruction: prompt.instruction, meters: 0, departure: false),
      ]);
    } else {
      placed[firstLong].addAll([
        for (final prompt in laid[index])
          if (!prompt.departure)
            (
              instruction: prompt.instruction,
              meters: lengths[firstLong],
              departure: false,
            ),
      ]);
    }
  }
  return placed;
}

/// Whether a step [meters] long has length, which a step of one vertex, or of
/// vertices standing on one place, has not.
bool _hasLength(double meters) => meters > 0;

/// Whether [vertex] names a place: it states a longitude and a latitude, and
/// both are finite.
bool _namesPlace(List<double> vertex) =>
    vertex.length >= 2 && vertex[0].isFinite && vertex[1].isFinite;
