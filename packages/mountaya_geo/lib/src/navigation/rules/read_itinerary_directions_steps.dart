import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/navigation_step.dart';
import '../contracts/navigation_steps_reading.dart';
import 'maneuver_of.dart';
import 'steps_tile.dart';
import 'way_name.dart';

/// The steps of a REST directions segment read into the one vocabulary every
/// navigation rule reads, the list refused whole where it does not tile the
/// segment's geometry (`geo.navigation.steps`).
///
/// A maneuver is read as written, and one REST does not spell, the Data API's
/// SCREAMING_SNAKE included, as `unknown`. An empty name and the `-` the API
/// writes for an unnamed way read as no name, and every other member is read
/// as sent. A list is refused, never repaired, unless its ranges cover the
/// geometry once in travel order.
///
/// [steps] is the segment's `steps` as REST sends them, `null` for a segment
/// with none, a `linestring` one, and [coordinateCount] the number of vertices
/// in the segment's geometry, the index basis of the steps. A refused list
/// reads as no steps, and the segment is followed as one with none.
NavigationStepsReading readItineraryDirectionsSteps(
  List<rest_schema.ItineraryDirectionsStep>? steps, {
  required int coordinateCount,
}) => stepsReading([
  for (final step in steps ?? const <rest_schema.ItineraryDirectionsStep>[])
    NavigationStep(
      fromIndex: step.from_index,
      toIndex: step.to_index,
      maneuver: maneuverOf(step.type),
      name: wayName(step.name),
      distance: step.distance,
      duration: step.duration,
      exitNumber: step.exit_number,
    ),
], coordinateCount);
