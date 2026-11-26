import 'package:mountaya_geo/mountaya_geo.dart' show NavigationInstruction;

import '../contracts/navigation_voice.dart';

/// A voice that says nothing: a navigation driven by it is a silent one, whose maneuvers a
/// traveller reads on the screen alone.
///
/// It is the engine's default, so no app starts speaking over a traveller's own audio before it
/// asks to.
final class InertNavigationVoice implements NavigationVoice {
  /// Creates a voice that says nothing.
  const InertNavigationVoice();

  /// Does nothing.
  @override
  void say(NavigationInstruction instruction) {}

  /// Does nothing.
  @override
  void hush() {}
}
