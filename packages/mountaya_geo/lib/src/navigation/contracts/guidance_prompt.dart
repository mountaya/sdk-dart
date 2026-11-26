import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'navigation_instruction.dart';

/// One maneuver said aloud before the traveller reaches it
/// (`geo.navigation.prompts`): the instruction said, and how far before the
/// end of the step that leads to it the prompt falls due, its trigger.
///
/// Two are equal where they hold one place, one instruction and the same
/// distance, as Geo compares a number: `NaN` the same as `NaN` and 0 another
/// than -0.
@immutable
final class GuidancePrompt {
  /// The prompt numbered [id] in its route, saying [instruction] [meters]
  /// before the end of its step.
  const GuidancePrompt({
    required this.id,
    required this.instruction,
    required this.meters,
  });

  /// The prompt's place among every prompt of its route, counted from 0 in
  /// travel order.
  final int id;

  /// The maneuver said.
  final NavigationInstruction instruction;

  /// The distance before the end of its step at which the prompt falls due,
  /// its trigger.
  final double meters;

  @override
  bool operator ==(Object other) =>
      other is GuidancePrompt &&
      other.id == id &&
      other.instruction == instruction &&
      geoEquals(other.meters, meters);

  @override
  int get hashCode => Object.hash(id, instruction, geoHash(meters));

  @override
  String toString() => 'GuidancePrompt($id, $instruction, meters: $meters)';
}
