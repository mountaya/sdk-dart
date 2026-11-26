/// What Trail writes on screen and says, the same English in the three native SDKs' Trail.
library;

import 'package:mountaya_geo/mountaya_geo.dart';

/// What Trail writes on screen, the same English in the three native SDKs' Trail.
abstract final class Words {
  /// The notice standing in place of the map and the search where no publishable key is set.
  static const String notice =
      'Add your publishable key to see the map. See the README, Examples you can run.';

  /// The notice a map the API refuses shows.
  static const String mapRefused =
      "The map was refused: check the key's tiles scope.";

  /// What a disabled search box says, the contract's own words.
  static const String searchNeedsSession =
      'Search needs a session token (MOUNTAYA_SESSION_URL)';

  /// The switch that walks the route with the replay in place of the device's positions.
  static const String replay = 'Replay';

  /// The control that starts following the itinerary.
  static const String start = 'Start';

  /// The control that ends the navigation.
  static const String stop = 'Stop';

  /// What the screen shows once the traveller has arrived at the end of the route.
  static const String arrived = 'You have arrived';

  /// The handle that opens the sheet onto the itinerary's tables, and closes it.
  static const String details = 'Itinerary details';

  /// What is left of the route, `<distance> left · <duration> · arrive at <time>`, each part left
  /// out where it is `null` or empty.
  static String progress({
    required String distance,
    String? duration,
    String? arrival,
  }) => [
    '$distance left',
    if (duration != null && duration.isNotEmpty) duration,
    if (arrival != null) 'arrive at $arrival',
  ].join(' · ');
}

// trail: trail.voice
/// The sentence Trail shows and says for [instruction]: one for every [NavigationInstructionKey],
/// with no default case, so the analyzer names each key a later contract adds.
///
/// A key is said with the way's [NavigationInstruction.name] or plain, its `Plain` twin, and a
/// roundabout with its [NavigationInstruction.exit].
///
/// The same English in the three native SDKs' Trail.
String sentence(NavigationInstruction instruction) {
  final name = instruction.name ?? '';
  final exit = instruction.exit ?? 0;
  return switch (instruction.key) {
    NavigationInstructionKey.continue_ => 'Continue on $name',
    NavigationInstructionKey.continuePlain => 'Continue straight',
    NavigationInstructionKey.depart => 'Head out on $name',
    NavigationInstructionKey.departPlain => 'Head out',
    NavigationInstructionKey.enterRoundabout =>
      'Enter the roundabout onto $name',
    NavigationInstructionKey.enterRoundaboutPlain => 'Enter the roundabout',
    NavigationInstructionKey.exitRoundabout => 'Exit the roundabout onto $name',
    NavigationInstructionKey.exitRoundaboutPlain => 'Exit the roundabout',
    NavigationInstructionKey.goal => 'Arrive at your destination on $name',
    NavigationInstructionKey.goalPlain => 'Arrive at your destination',
    NavigationInstructionKey.keepLeft => 'Keep left onto $name',
    NavigationInstructionKey.keepLeftPlain => 'Keep left',
    NavigationInstructionKey.keepRight => 'Keep right onto $name',
    NavigationInstructionKey.keepRightPlain => 'Keep right',
    NavigationInstructionKey.roundaboutExit =>
      'At the roundabout, take exit $exit onto $name',
    NavigationInstructionKey.roundaboutExitPlain =>
      'At the roundabout, take exit $exit',
    NavigationInstructionKey.sharpLeft => 'Make a sharp left onto $name',
    NavigationInstructionKey.sharpLeftPlain => 'Make a sharp left',
    NavigationInstructionKey.sharpRight => 'Make a sharp right onto $name',
    NavigationInstructionKey.sharpRightPlain => 'Make a sharp right',
    NavigationInstructionKey.slightLeft => 'Bear left onto $name',
    NavigationInstructionKey.slightLeftPlain => 'Bear left',
    NavigationInstructionKey.slightRight => 'Bear right onto $name',
    NavigationInstructionKey.slightRightPlain => 'Bear right',
    NavigationInstructionKey.turnLeft => 'Turn left onto $name',
    NavigationInstructionKey.turnLeftPlain => 'Turn left',
    NavigationInstructionKey.turnRight => 'Turn right onto $name',
    NavigationInstructionKey.turnRightPlain => 'Turn right',
    NavigationInstructionKey.unknown => 'Continue on $name',
    NavigationInstructionKey.unknownPlain => 'Continue',
    NavigationInstructionKey.uturn => 'Make a U-turn onto $name',
    NavigationInstructionKey.uturnPlain => 'Make a U-turn',
    NavigationInstructionKey.waypoint => 'Pass $name',
    NavigationInstructionKey.waypointPlain => 'Pass a waypoint',
  };
}
