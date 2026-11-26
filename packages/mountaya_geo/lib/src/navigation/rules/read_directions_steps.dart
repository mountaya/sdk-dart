import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/navigation_step.dart';
import '../contracts/navigation_steps_reading.dart';
import 'maneuver_of.dart';
import 'steps_tile.dart';
import 'way_name.dart';

/// The steps of a Data API route read into the one vocabulary every
/// navigation rule reads, REST's, the list refused whole where it does not
/// tile the route's geometry (`geo.navigation.steps`).
///
/// A maneuver reads as its REST member (`TURN_LEFT` is `turn-left`), and one
/// the Data API does not spell, REST's kebab-case included, as `unknown`, so a
/// maneuver the API adds after this build is said as one it knows and the
/// step is never dropped. An empty name and the `-` the API writes for an
/// unnamed way read as no name; a distance, a duration and an exit are read as
/// sent, none where the step states none, as a field left unselected states
/// none. A list is refused, never repaired, unless its ranges cover the
/// geometry once in travel order, and so is one holding a step that states no
/// range, since it indexes no vertex.
///
/// [steps] is the route's `steps` as the Data API sends them, or `null` where
/// it sends none, and [coordinateCount] the number of vertices in the route's
/// geometry, the index basis of the steps. A refused list reads as no steps,
/// and the route is followed as one with none.
NavigationStepsReading readDirectionsSteps(
  List<data_schema.DirectionsStep>? steps, {
  required int coordinateCount,
}) {
  if (steps == null || steps.isEmpty) {
    return stepsReading(const [], coordinateCount);
  }
  final read = <NavigationStep>[];
  for (final step in steps) {
    final fromIndex = step.fromIndex;
    final toIndex = step.toIndex;
    if (fromIndex == null || toIndex == null) return refusedSteps;
    read.add(
      NavigationStep(
        fromIndex: fromIndex,
        toIndex: toIndex,
        maneuver: dataManeuverOf(step.type),
        name: wayName(step.name),
        distance: step.distance,
        duration: step.duration,
        exitNumber: step.exitNumber,
      ),
    );
  }
  return stepsReading(read, coordinateCount);
}
