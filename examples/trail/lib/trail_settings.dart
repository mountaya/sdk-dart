/// What Trail reads from its environment, read once, into the one value its root takes.
library;

import 'dart:ui' show PlatformDispatcher;

/// Trail's settings, the contract's `sdk/trail.yaml` `settings` an app reads, and the device's
/// language: each read once, as the app starts, into this one value
/// [TrailSettings.fromEnvironment] answers, so a test hands in its own.
final class TrailSettings {
  /// Settings a test states: none of the three by default, English, and the replay at 10 m/s.
  const TrailSettings({
    this.publishableKey,
    this.itineraryId,
    this.sessionUrl,
    this.language = 'en',
    this.replayMetersPerSecond = 10,
  });

  /// The settings the build was given, `flutter run --dart-define-from-file=.env`, a value left
  /// empty read as none, and the language the device's reader prefers first.
  ///
  /// Each setting is read where the compiler can see it, so a release build compiles in what it
  /// was given, and the size gate's build compiles in trail.yaml's placeholders.
  factory TrailSettings.fromEnvironment() => TrailSettings(
    publishableKey: _stated(_publishableKey),
    itineraryId: _stated(_itineraryId),
    sessionUrl: switch (_stated(_sessionUrl)) {
      final address? => Uri.tryParse(address),
      null => null,
    },
    language: PlatformDispatcher.instance.locale.toLanguageTag(),
  );

  /// The `MOUNTAYA_PUBLISHABLE_KEY` the build was given.
  static const String _publishableKey = String.fromEnvironment(
    'MOUNTAYA_PUBLISHABLE_KEY',
  );

  /// The `MOUNTAYA_ITINERARY_ID` the build was given.
  static const String _itineraryId = String.fromEnvironment(
    'MOUNTAYA_ITINERARY_ID',
  );

  /// The `MOUNTAYA_SESSION_URL` the build was given.
  static const String _sessionUrl = String.fromEnvironment(
    'MOUNTAYA_SESSION_URL',
  );

  /// `MOUNTAYA_PUBLISHABLE_KEY`: the organization's publishable key, with the `tiles`,
  /// `publishing` and `data` scopes.
  ///
  /// Without it Trail shows a notice in place of the map and the search, and runs the rest on
  /// its demo itinerary.
  final String? publishableKey;

  /// `MOUNTAYA_ITINERARY_ID`: a published itinerary the key reads, shown and followed in place of
  /// the demo itinerary.
  final String? itineraryId;

  /// `MOUNTAYA_SESSION_URL`: where the client posts for a session, which search needs, answered
  /// with the `Session` `postSession` mints, as `mise run trail:session` answers it.
  final Uri? sessionUrl;

  /// The language the client, the units and the voice each speak, as a BCP 47 tag: the one the
  /// device's reader prefers first, which trail.yaml's `trail.client` asks for.
  final String language;

  /// How fast the replay walks the route while Replay is on, in meters a second: 10 for a person
  /// watching, and what the journey's test hands in for its own.
  final double replayMetersPerSecond;
}

String? _stated(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
