import '../contracts/navigation_step.dart';
import '../contracts/navigation_steps_reading.dart';

/// Whether [steps] cover a geometry of [coordinateCount] vertices once, in
/// travel order (`geo.navigation.steps`).
///
/// The first step starts on vertex 0, each later one starts on the vertex the
/// one before it ends on, the last ends on the last vertex, and none ends
/// before it starts, which holds every index within the geometry as well. A
/// step may start and end on one vertex. An empty list tiles nothing.
bool stepsTile(List<NavigationStep> steps, int coordinateCount) {
  var expected = 0;
  for (final step in steps) {
    if (step.fromIndex != expected || step.toIndex < step.fromIndex) {
      return false;
    }
    expected = step.toIndex;
  }
  return steps.isNotEmpty && expected == coordinateCount - 1;
}

/// The reading of a refused list: refused, and no steps.
const NavigationStepsReading refusedSteps = NavigationStepsReading(
  refused: true,
  steps: [],
);

/// [steps] read to the tiling rule, whole: as they are where there are none or
/// they tile a geometry of [coordinateCount] vertices, and refused, with no
/// steps, otherwise.
///
/// A list is refused rather than repaired, since a repair would be a guess at
/// where a maneuver is.
NavigationStepsReading stepsReading(
  List<NavigationStep> steps,
  int coordinateCount,
) => steps.isEmpty || stepsTile(steps, coordinateCount)
    ? NavigationStepsReading(refused: false, steps: steps)
    : refusedSteps;
