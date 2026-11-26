import '../contracts/location_source.dart';

/// A location that never moves: it states no position at all, so every position a navigation
/// reads is one the app hands to `NavigationEngine.setPosition` itself.
///
/// It is the engine's default, for an app whose positions come from elsewhere: its own location
/// stack, a recorded track, a test.
final class InertLocationSource extends LocationSource {
  /// Creates a source that states nothing.
  const InertLocationSource();

  /// Does nothing: no position is ever delivered.
  @override
  void start(void Function(List<double> position) deliver) {}

  /// Does nothing.
  @override
  void stop() {}
}
