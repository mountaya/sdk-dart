/// The navigation plugin's channel, declared once: Pigeon prints its Dart, Swift and Kotlin sides
/// from this file (SPEC.md section 3), in their platform-channel form alone.
///
/// Each message carries values: a fix, where the app stands on location access, the rate the reader
/// reads at, a failure of the reader, a sentence to say and what became of it. The native sides
/// read the platform and decide nothing (SPEC.md section 8).
///
/// Printed from the package's directory with `dart run pigeon --input pigeons/messages.dart`.
library;

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'mountaya_navigation_flutter',
    dartOut: 'lib/src/seams/pigeon/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/com/mountaya/flutter/navigation/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.mountaya.flutter.navigation'),
    swiftOut:
        'ios/mountaya_navigation_flutter/Sources/mountaya_navigation_flutter/Messages.g.swift',
  ),
)
/// Whether the app may read the device's location, as the platform states it: never asked,
/// restricted by a policy the reader cannot change, refused, granted while the app is in use, or
/// granted always.
enum LocationAuthorizationMessage {
  notDetermined,
  restricted,
  denied,
  whenInUse,
  always,
}

/// How precisely the app may read the device's location: at full accuracy, or only
/// approximately.
enum LocationAccuracyMessage { full, reduced }

/// How often the location reader reads the device, and how far it lets the device move between
/// two fixes: every fix the platform reads for a navigation, or fewer, for a traveller on foot.
enum LocationRateMessage { navigation, walking }

/// Where the app stands on location access: whether it may read a location, and how precisely.
class LocationStandingMessage {
  LocationStandingMessage({
    required this.authorization,
    required this.accuracy,
  });

  /// Whether the app may read the device's location.
  LocationAuthorizationMessage authorization;

  /// How precisely it may read it.
  LocationAccuracyMessage accuracy;
}

/// What became of the host's request to keep reading with the screen off: off where it asked for
/// none; on where the app declares the platform's background location mode; refused where it asked
/// for it and the app declares no background location mode; and each of the last two without audio
/// where the app declares no background audio mode either, `audio` under iOS's `UIBackgroundModes`,
/// so a voice says nothing with the screen off.
///
/// Android has no such mode, and never answers without audio.
enum BackgroundUpdatesMessage {
  off,
  on,
  onWithoutAudio,
  refused,
  refusedWithoutAudio,
}

/// A failure of the location reader: the device has no satellite positioning to read, location
/// access went between the reader's check and its request or as it read, the device's location is
/// turned off, the platform's location services reported a failure of their own, or they cannot fix
/// a position yet and keep trying, which Dart lets pass.
enum LocationFailureMessage {
  noProvider,
  permissionRevoked,
  providerDisabled,
  platformFailed,
  locationUnknown,
}

/// What the location reader tells while it is listened to: a fix, a change of where the app
/// stands on location access, or a failure of the reader.
sealed class LocationEventMessage {}

/// A fix as the platform reported it: the position in degrees, and how far from it the device may
/// stand in meters, where the platform states it.
class LocationFixEvent extends LocationEventMessage {
  LocationFixEvent({
    required this.longitude,
    required this.latitude,
    this.accuracyMeters,
  });

  /// The longitude, in degrees.
  double longitude;

  /// The latitude, in degrees.
  double latitude;

  /// How far from the position the device may stand, in meters, or null where the platform
  /// states nothing; negative where the platform marks the fix invalid, as Core Location does,
  /// which Dart drops.
  double? accuracyMeters;
}

/// Where the app stands on location access, told as the reader is listened to and again on each
/// change.
class LocationStandingEvent extends LocationEventMessage {
  LocationStandingEvent({required this.standing});

  /// Where the app now stands.
  LocationStandingMessage standing;
}

/// A failure of the location reader, told as it meets it.
///
/// The reader keeps reading where it can: a recheck asks the platform again, and fixes resume once
/// it hands them again.
class LocationFailureEvent extends LocationEventMessage {
  LocationFailureEvent({required this.failure, this.detail});

  /// Which failure it is.
  LocationFailureMessage failure;

  /// What the platform said of it, or null where it said nothing: on iOS the error the location
  /// services reported, and on Android what a revoked permission threw.
  String? detail;
}

/// What became of a sentence: said to its end, interrupted by a hush, a close or another app
/// taking the audio, not said since the device holds no voice for its language, or not said
/// since the platform's speech engine failed.
enum SpeechOutcomeMessage { spoken, interrupted, unavailable, failed }

/// A failure of the platform's speech: its engine did not start, so nothing is said, or the
/// platform refused the audio a sentence is said in, which is said all the same.
enum SpeechFailureMessage { engineUnavailable, audioRefused }

/// What became of a sentence, and the failure of the platform's speech it met, where it met one.
class SpeechAnswerMessage {
  SpeechAnswerMessage({required this.outcome, this.failure, this.detail});

  /// What became of the sentence.
  SpeechOutcomeMessage outcome;

  /// The failure the sentence met, or null where it met none: an engine that did not start, the
  /// sentence settled as failed; or a refusal of its audio, iOS's audio session refused, as it is
  /// to an app in the background that declares no background audio mode and while a call holds
  /// it, or Android's audio focus refused, the sentence said all the same, over other apps' audio
  /// or unheard.
  SpeechFailureMessage? failure;

  /// What the platform said of the failure, or null where it said nothing.
  String? detail;
}

/// What became of the platform's speech engine as it started: whether it started, and where it
/// did not, what the platform said.
class SpeechStartMessage {
  SpeechStartMessage({required this.isStarted, this.detail});

  /// Whether the engine started, so sentences are said.
  bool isStarted;

  /// What the platform said as the engine failed to start, or null where it said nothing.
  String? detail;
}

/// The location reader's commands.
///
/// The reader never asks for location access.
@HostApi()
abstract class LocationHostApi {
  /// Reads where the app stands on location access, without asking the reader anything.
  LocationStandingMessage readStanding();

  /// Reads where the app stands again, and starts or stops the reader's updates as it now
  /// allows while the reader is listened to.
  LocationStandingMessage recheckPermission();

  /// Has the reader read at `rate`: as it starts, sent before the stream is listened to, and from
  /// its next fix where its updates are already running.
  void setRate(LocationRateMessage rate);

  /// Asks the reader to keep reading with the screen off, or not to, answering what became of
  /// the request.
  BackgroundUpdatesMessage setBackgroundUpdates(bool enabled);
}

/// The platform's speech, which says each sentence in turn and reports what became of it.
@HostApi()
abstract class SpeechHostApi {
  /// Starts the platform's speech engine ahead of the first sentence, answering once the engine
  /// reports whether it started.
  @asyncCallback
  SpeechStartMessage prepare();

  /// Says `text` after anything said before it, in the voice of `language`, a BCP 47 tag, or in
  /// the platform's own voice where `language` is null; answers once the sentence is settled,
  /// with the refusal of its audio where the platform refused it.
  @asyncCallback
  SpeechAnswerMessage say(String text, String? language);

  /// Stops what is being said and drops what waits to be, each settled as interrupted.
  void hush();

  /// Hushes, then shuts the platform's speech engine down.
  void close();
}

/// The streams the native side tells.
///
/// Listening starts the platform's updates, and cancelling stops them.
@EventChannelApi()
abstract class NavigationEventApi {
  /// The location reader: fixes at full accuracy while the app holds a permission to read them,
  /// each change of where the app stands, and each failure the reader meets.
  LocationEventMessage locationEvents();
}
