import 'navigation_instruction_argument.dart';

/// The arguments of a maneuver's own key: the way's name, or the waypoint's.
const List<NavigationInstructionArgument> _named = [
  NavigationInstructionArgument.name,
];

/// The arguments of a `Plain` key: none.
const List<NavigationInstructionArgument> _plain = [];

/// Every copy key a step's instruction is said with, a closed set, so a
/// host's strings that hold a sentence for each key say every instruction
/// there is (`geo.navigation.instruction-keys`).
///
/// Each maneuver of REST's `ManeuverType` has two keys: its own member, which
/// takes the way's name, and the member followed by `Plain`, which takes
/// nothing and is said where no way is named. A roundabout entered or left
/// with an exit greater than 0 is said with a shared pair instead,
/// [roundaboutExit], which takes the exit and the name, and
/// [roundaboutExitPlain], which takes the exit alone. A waypoint an
/// itinerary's route passes before its end is said by the same two-key rule,
/// [waypoint] with the waypoint's name and [waypointPlain] where it has none,
/// so a traveller is told an arrival only where the route ends. These are the
/// keys a studio's maneuver copy already holds, so that copy resolves them by
/// [id] as they are.
///
/// The keys are fixed by the contract's version rather than by the wire, so
/// this is a Dart `enum`, and a host's `switch` over it is exhaustive: a host
/// that maps every key to its words is told by the analyzer when the contract
/// adds one.
///
/// ```dart
/// String say(NavigationInstruction instruction) =>
///     switch (instruction.key) {
///       NavigationInstructionKey.turnLeft => 'Turn left onto '
///           '${instruction.name}',
///       NavigationInstructionKey.turnLeftPlain => 'Turn left',
///       // ...one sentence for every other key.
///     };
/// ```
///
/// Each value is the camel-cased spelling of its [id], but for [continue_]:
/// `continue` is a reserved word in Dart, so the key whose id is `continue`
/// takes a trailing `_`, as `ManeuverType.continue_` and `dart:io`'s
/// `HttpStatus.continue_` write the same word. The values are declared in the
/// order of their ids, the order the contract lists them in.
enum NavigationInstructionKey {
  /// The instruction to continue onto a named way: the key whose id is
  /// `continue`.
  continue_('continue', _named),

  /// The instruction to continue, where no way is named.
  continuePlain('continuePlain', _plain),

  /// The instruction to depart along a named way.
  depart('depart', _named),

  /// The instruction to depart, where no way is named.
  departPlain('departPlain', _plain),

  /// The instruction to enter a roundabout onto a named way, where it names no
  /// exit.
  enterRoundabout('enter-roundabout', _named),

  /// The instruction to enter a roundabout, where it names no exit and no way.
  enterRoundaboutPlain('enter-roundaboutPlain', _plain),

  /// The instruction to leave a roundabout onto a named way, where it names no
  /// exit.
  exitRoundabout('exit-roundabout', _named),

  /// The instruction to leave a roundabout, where it names no exit and no way.
  exitRoundaboutPlain('exit-roundaboutPlain', _plain),

  /// The instruction to arrive, on a named way.
  goal('goal', _named),

  /// The instruction to arrive, where no way is named.
  goalPlain('goalPlain', _plain),

  /// The instruction to keep left onto a named way.
  keepLeft('keep-left', _named),

  /// The instruction to keep left, where no way is named.
  keepLeftPlain('keep-leftPlain', _plain),

  /// The instruction to keep right onto a named way.
  keepRight('keep-right', _named),

  /// The instruction to keep right, where no way is named.
  keepRightPlain('keep-rightPlain', _plain),

  /// The instruction to take a roundabout's exit onto a named way.
  roundaboutExit('roundaboutExit', [
    NavigationInstructionArgument.exit,
    NavigationInstructionArgument.name,
  ]),

  /// The instruction to take a roundabout's exit, where no way is named.
  roundaboutExitPlain('roundaboutExitPlain', [
    NavigationInstructionArgument.exit,
  ]),

  /// The instruction to turn sharp left onto a named way.
  sharpLeft('sharp-left', _named),

  /// The instruction to turn sharp left, where no way is named.
  sharpLeftPlain('sharp-leftPlain', _plain),

  /// The instruction to turn sharp right onto a named way.
  sharpRight('sharp-right', _named),

  /// The instruction to turn sharp right, where no way is named.
  sharpRightPlain('sharp-rightPlain', _plain),

  /// The instruction to turn slightly left onto a named way.
  slightLeft('slight-left', _named),

  /// The instruction to turn slightly left, where no way is named.
  slightLeftPlain('slight-leftPlain', _plain),

  /// The instruction to turn slightly right onto a named way.
  slightRight('slight-right', _named),

  /// The instruction to turn slightly right, where no way is named.
  slightRightPlain('slight-rightPlain', _plain),

  /// The instruction to turn left onto a named way.
  turnLeft('turn-left', _named),

  /// The instruction to turn left, where no way is named.
  turnLeftPlain('turn-leftPlain', _plain),

  /// The instruction to turn right onto a named way.
  turnRight('turn-right', _named),

  /// The instruction to turn right, where no way is named.
  turnRightPlain('turn-rightPlain', _plain),

  /// A maneuver outside the contract's set, onto a named way.
  unknown('unknown', _named),

  /// A maneuver outside the contract's set, where no way is named.
  unknownPlain('unknownPlain', _plain),

  /// The instruction to make a U-turn onto a named way.
  uturn('uturn', _named),

  /// The instruction to make a U-turn, where no way is named.
  uturnPlain('uturnPlain', _plain),

  /// The instruction to pass a named waypoint an itinerary's route reaches
  /// before its end, and carry on: the waypoint's name.
  waypoint('waypoint', _named),

  /// The instruction to pass a waypoint an itinerary's route reaches before its
  /// end, where it has no name.
  waypointPlain('waypointPlain', _plain);

  const NavigationInstructionKey(this.id, this.arguments);

  /// The key's id, as the contract spells it and a host's strings are keyed
  /// by.
  final String id;

  /// The arguments the key takes, in the order it takes them.
  final List<NavigationInstructionArgument> arguments;
}
