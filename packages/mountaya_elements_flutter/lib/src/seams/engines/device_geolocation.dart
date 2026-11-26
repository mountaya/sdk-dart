import 'dart:async';

import 'package:flutter/services.dart';

import '../contracts/geolocation.dart';
import '../contracts/geolocation_fix.dart';
import '../contracts/geolocation_permission.dart';
import '../contracts/geolocation_refusal.dart';
import '../pigeon/messages.g.dart';

/// The code Pigeon raises where no native side answers the channel.
const String _channelError = 'channel-error';

/// The device's position from the platform's location services, one fix at a time, for a map to
/// frame (`map.camera.locate`), read over the plugin's native side.
///
/// It never asks for location access: it reads a fix only while the app holds a permission to at
/// full accuracy, `whenInUse` or `always` with full accuracy on iOS and `ACCESS_FINE_LOCATION` on
/// Android, so the prompt, its wording and its moment stay the app's. A fix asked for before the
/// app has asked answers [GeolocationRefusal.denied], and the permission reads
/// [GeolocationPermission.prompt], which is the app's cue to run its own flow. A reader who allowed
/// only an approximate location is located nowhere rather than kilometres away: it answers
/// [GeolocationRefusal.denied], and the permission reads [GeolocationPermission.denied].
///
/// A fix the platform made within [locateMaxFixAge], the last minute, is answered at once;
/// otherwise it asks the platform for one and answers [GeolocationRefusal.unavailable] where none
/// arrives within [locateFixWait], ten seconds, waiting on a timer a test's fake clock drives. A fix
/// the platform marks invalid, Core Location's negative accuracy, locates nobody: a held one is
/// asked for again, and one asked for answers [GeolocationRefusal.unavailable]. Asking again while
/// a fix is awaited waits for the same one. Where no native side answers, as under `flutter test`, it answers
/// [GeolocationRefusal.noApi] and the permission reads [GeolocationPermission.unknown], as a
/// platform with no location services does.
///
/// The native side makes nothing until it is asked, so a map that never locates touches no
/// location service.
final class DeviceGeolocation implements Geolocation {
  /// Creates a geolocation over the plugin's native side.
  DeviceGeolocation() : _api = GeolocationHostApi();

  final GeolocationHostApi _api;
  Future<GeolocationFix>? _locating;

  /// Answers the device's position, or the reason there is none.
  @override
  Future<GeolocationFix> locate() {
    if (_locating case final locating?) return locating;
    final locating = _locate().whenComplete(() => _locating = null);
    _locating = locating;
    return locating;
  }

  /// Answers what asking for a fix would do, without asking anyone:
  /// [GeolocationPermission.prompt] where the app never asked, [GeolocationPermission.granted]
  /// where it holds a permission at full accuracy, and [GeolocationPermission.denied] otherwise.
  @override
  Future<GeolocationPermission> permission() async {
    try {
      return _permissionOf(await _api.readStanding());
    } on PlatformException {
      return GeolocationPermission.unknown;
    }
  }

  @override
  String toString() => 'DeviceGeolocation';

  Future<GeolocationFix> _locate() async {
    try {
      final standing = await _api.readStanding();
      if (_permissionOf(standing) != GeolocationPermission.granted) {
        return const GeolocationFix.refused(GeolocationRefusal.denied);
      }
      final held = await _api.lastReading();
      if (held
          case GeolocationReadingMessage(
            :final longitude,
            :final latitude,
            :final accuracyMeters?,
            :final ageMilliseconds,
          )
          when accuracyMeters >= 0 &&
              ageMilliseconds <= locateMaxFixAge.inMilliseconds) {
        return GeolocationFix.located(
          position: [longitude, latitude],
          accuracyMeters: accuracyMeters,
        );
      }
      final answer = await _api.requestReading().timeout(
        locateFixWait,
        onTimeout: _giveUp,
      );
      return _fixOf(answer);
    } on PlatformException catch (error) {
      return GeolocationFix.refused(
        error.code == _channelError
            ? GeolocationRefusal.noApi
            : GeolocationRefusal.unavailable,
      );
    }
  }

  /// Stops asking the platform for the fix the timeout gave up on.
  Future<GeolocationAnswerMessage> _giveUp() async {
    await _api.cancelReading();
    return GeolocationAnswerMessage(
      outcome: GeolocationOutcomeMessage.unavailable,
    );
  }
}

/// What asking for a fix would do, from where the app stands: never asked reads as a prompt, a
/// permission at full accuracy as granted, and an approximate one, a refusal or a restriction as
/// denied.
GeolocationPermission _permissionOf(GeolocationStandingMessage standing) =>
    switch (standing.authorization) {
      GeolocationAuthorizationMessage.notDetermined =>
        GeolocationPermission.prompt,
      GeolocationAuthorizationMessage.restricted ||
      GeolocationAuthorizationMessage.denied => GeolocationPermission.denied,
      GeolocationAuthorizationMessage.whenInUse ||
      GeolocationAuthorizationMessage.always => switch (standing.accuracy) {
        GeolocationAccuracyMessage.full => GeolocationPermission.granted,
        GeolocationAccuracyMessage.reduced => GeolocationPermission.denied,
      },
    };

/// The fix [answer] carries, a fix of no stated accuracy as one of none, and one the platform
/// marks invalid by a negative accuracy, as Core Location does, as none found: the platform answers
/// one request with one fix, so no other comes.
GeolocationFix _fixOf(GeolocationAnswerMessage answer) =>
    switch (answer.outcome) {
      GeolocationOutcomeMessage.located => switch (answer.reading) {
        GeolocationReadingMessage(:final accuracyMeters?)
            when accuracyMeters < 0 =>
          const GeolocationFix.refused(GeolocationRefusal.unavailable),
        final reading? => GeolocationFix.located(
          position: [reading.longitude, reading.latitude],
          accuracyMeters: reading.accuracyMeters ?? 0,
        ),
        null => const GeolocationFix.refused(GeolocationRefusal.unavailable),
      },
      GeolocationOutcomeMessage.denied => const GeolocationFix.refused(
        GeolocationRefusal.denied,
      ),
      GeolocationOutcomeMessage.unavailable => const GeolocationFix.refused(
        GeolocationRefusal.unavailable,
      ),
    };
