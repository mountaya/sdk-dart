import 'package:mountaya_geo/mountaya_geo.dart' show FollowedRoute;

import '../engines/stream_location_source.dart';

/// Where a navigation's positions come from: the device's, a replay along the route followed,
/// none at all, or the app's own.
///
/// An engine starts it when a navigation starts and stops it when the navigation stops, and hands
/// each position it states to the engine as `NavigationEngine.setPosition` takes one:
/// `[longitude, latitude]` in degrees, with an optional altitude the engine does not read.
///
/// A source never asks for location access and never keeps reading with the screen off unless the
/// app asks it to: both are the app's decisions, with the review consequences only the app can
/// weigh, so a source reads under a permission the app already holds. The engine closes no source
/// it was handed; the app that made one ends it.
///
/// An app's own source implements [start] and [stop], and [follow] where it walks the route,
/// or extends this class to take [follow]'s default.
abstract class LocationSource {
  /// Creates a source; for a class that extends this one.
  const LocationSource();

  /// A source that states each position [positions] emits, listened to from [start] to [stop],
  /// for an app that already reads the device's location through its own stack.
  ///
  /// Each [start] listens to [positions] again, so a single-subscription stream serves one
  /// navigation, from its first start to its stop; an app that starts the navigation again hands
  /// a broadcast stream. A position the engine refuses, the [ArgumentError] it throws, and each
  /// error on [positions] are told to [onError], and the next position is read; with no
  /// [onError], each reaches the zone the source was started in as an uncaught error, and the
  /// next position is read all the same.
  factory LocationSource.fromStream(
    Stream<List<double>> positions, {
    void Function(Object error)? onError,
  }) => StreamLocationSource(positions, onError: onError);

  /// Begins stating positions, each handed to [deliver] until [stop].
  ///
  /// [deliver] throws an [ArgumentError] for a position that names no place, which the engine
  /// refuses and reads nothing of; the source decides what follows. Starting a source that is
  /// started does nothing.
  void start(void Function(List<double> position) deliver);

  /// Ends the positions: nothing more is delivered until the next [start].
  ///
  /// Stopping a source that is stopped does nothing.
  void stop();

  /// Called with each route the navigation follows, and with `null` where it stops following one.
  ///
  /// A replay walks the route it is told of. A source that reads the device has nothing to do
  /// with it, since the device states where the traveller is whatever route they follow, which is
  /// what this default does.
  void follow(FollowedRoute? route) {}
}
