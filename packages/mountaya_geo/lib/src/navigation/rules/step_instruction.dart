import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/navigation_instruction.dart';
import '../contracts/navigation_instruction_key.dart';
import '../contracts/navigation_step.dart';
import 'maneuver_of.dart';
import 'way_name.dart';

/// Every key by its id.
final Map<String, NavigationInstructionKey> _keysById = {
  for (final key in NavigationInstructionKey.values) key.id: key,
};

/// The key each maneuver of the contract's set is said with where a way is
/// named: its own member.
final Map<rest_schema.ManeuverType, NavigationInstructionKey> _namedKeys = {
  for (final maneuver in navigationManeuvers)
    maneuver: _keysById[maneuver.value] ?? NavigationInstructionKey.unknown,
};

/// The key each maneuver of the contract's set is said with where no way is
/// named: its `Plain` twin.
final Map<rest_schema.ManeuverType, NavigationInstructionKey> _plainKeys = {
  for (final maneuver in navigationManeuvers)
    maneuver:
        _keysById['${maneuver.value}Plain'] ??
        NavigationInstructionKey.unknownPlain,
};

/// The copy key [step]'s instruction is said with, and the arguments the key
/// takes, never the sentence: the words are the host's strings'
/// (`geo.navigation.instruction-keys`).
///
/// A way is named where the step's name is a string other than the empty one
/// and `-`, the API's word for an unnamed way. A roundabout,
/// `enter-roundabout` or `exit-roundabout`, with an exit greater than 0 is
/// said with the exit, since the exit is what a traveller needs there:
/// `roundaboutExit` with the exit and the name, or `roundaboutExitPlain` with
/// the exit alone. A [waypointManeuver] is said by the same rule, its name
/// the waypoint's: `waypoint` with the name, or `waypointPlain` where the
/// waypoint has none. Any other maneuver is said with its own key and the
/// name, or its `Plain` twin where no way is named; an exit on any other
/// maneuver, and one of 0 or less, names nothing. A maneuver outside the
/// contract's set is said as `unknown`.
NavigationInstruction stepInstruction(NavigationStep step) {
  final name = wayName(step.name);
  if (step.maneuver == waypointManeuver) {
    return name == null
        ? const NavigationInstruction(
            key: NavigationInstructionKey.waypointPlain,
          )
        : NavigationInstruction(
            key: NavigationInstructionKey.waypoint,
            name: name,
          );
  }
  final maneuver = maneuverOf(step.maneuver);
  final exit = step.exitNumber;
  final isRoundabout =
      maneuver == rest_schema.ManeuverType.enterRoundabout ||
      maneuver == rest_schema.ManeuverType.exitRoundabout;
  if (isRoundabout && exit != null && exit > 0) {
    return name == null
        ? NavigationInstruction(
            key: NavigationInstructionKey.roundaboutExitPlain,
            exit: exit,
          )
        : NavigationInstruction(
            key: NavigationInstructionKey.roundaboutExit,
            name: name,
            exit: exit,
          );
  }
  return name == null
      ? NavigationInstruction(
          key: _plainKeys[maneuver] ?? NavigationInstructionKey.unknownPlain,
        )
      : NavigationInstruction(
          key: _namedKeys[maneuver] ?? NavigationInstructionKey.unknown,
          name: name,
        );
}
