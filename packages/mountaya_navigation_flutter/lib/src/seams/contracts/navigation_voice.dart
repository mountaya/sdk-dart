import 'package:mountaya_geo/mountaya_geo.dart' show NavigationInstruction;

/// How a navigation tells a traveller of a maneuver aloud: the engine decides when a maneuver is
/// due, and the voice says it, in the host's words.
///
/// An instruction is a copy key and its arguments, never a sentence (`stepInstruction`), so a
/// voice turns it into the host's own words, in the host's own language, before it speaks. The
/// engine hands it each maneuver once, while the traveller is on the route, and asks it to stop
/// where the navigation stops or follows a new route. The engine closes no voice it was handed;
/// the app that made one ends it.
abstract interface class NavigationVoice {
  /// Announces the maneuver [instruction] names, the one the traveller reaches next, after
  /// anything said before it.
  void say(NavigationInstruction instruction);

  /// Stops what is being said, and drops what waits to be.
  void hush();
}
