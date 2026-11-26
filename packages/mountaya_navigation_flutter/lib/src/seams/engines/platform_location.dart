import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show Engine;

import '../contracts/location_accuracy.dart';
import '../contracts/location_authorization.dart';
import '../contracts/location_exception.dart';
import '../contracts/location_exception_kind.dart';
import '../contracts/location_fix.dart';
import '../contracts/location_rate.dart';
import '../contracts/location_standing.dart';
import '../pigeon/messages.g.dart';

/// What the native reader tells, one broadcast stream every reader in the app listens to, since the
/// plugin holds one reader per Flutter engine.
///
/// Its first listener starts the platform's updates and its last cancel stops them.
final Stream<LocationEventMessage> _events = locationEvents();

/// The device's location reader, over the plugin's native side, for a navigation: the fixes it
/// reads and where the app stands on location access.
///
/// It reads the platform and decides nothing but to drop a fix the platform marks invalid, by a
/// negative accuracy, as Core Location marks one, which places nobody; the native side hands every
/// fix on as the platform reports it. It never asks for location access: the native side
/// reads fixes only while the app holds a permission to, at full accuracy, and starts reading the
/// moment the app is granted one, so the prompt and its wording stay the app's. On iOS that is
/// `whenInUse` or `always` with full accuracy; on Android, `ACCESS_FINE_LOCATION`, read from the
/// GPS provider at the [LocationRate] asked for, a fix a second for a navigation. A traveller who
/// allowed only an approximate location is read nowhere rather than kilometres away.
///
/// [state] is where the app stands as last read, null until a read: by [readStanding], by
/// [recheckPermission], and as [fixes] is listened to and on each change the platform tells while
/// it is. [subscribe]'s stream tells each change, in order. Listening to [fixes] starts the platform's updates
/// and cancelling it stops them. [close] ends both and every stream [fixes] returned. A command
/// after [close] throws a [StateError].
final class PlatformLocation implements Engine<LocationStanding?> {
  /// Creates a reader over the plugin's native side.
  PlatformLocation() : _api = LocationHostApi();

  final LocationHostApi _api;
  final StreamController<LocationStanding?> _states =
      StreamController<LocationStanding?>.broadcast();
  final Map<
    StreamController<LocationFix>,
    StreamSubscription<LocationEventMessage>
  >
  _readers = {};
  LocationStanding? _state;
  bool _closed = false;

  /// Where the app stands on location access as last read, or null before any read.
  @override
  LocationStanding? get state => _state;

  /// Each change of [state], in order.
  @override
  Stream<LocationStanding?> subscribe() => _states.stream;

  /// Whether [close] was called.
  bool get isClosed => _closed;

  /// Reads where the app stands on location access, without asking the reader anything.
  ///
  /// A failure of the channel completes with the [PlatformException] it raised.
  Future<LocationStanding> readStanding() async {
    _ensureOpen('readStanding');
    final standing = _standingOf(await _api.readStanding());
    _hold(standing);
    return standing;
  }

  /// Reads where the app stands again and has the native reader start or stop reading as it now
  /// allows, for an app that just asked the reader for location access.
  ///
  /// The native side reads it again on its own as an Android activity resumes and as iOS tells a
  /// change, so this is for the moment between an app's own prompt and those.
  Future<LocationStanding> recheckPermission() async {
    _ensureOpen('recheckPermission');
    final standing = _standingOf(await _api.recheckPermission());
    _hold(standing);
    return standing;
  }

  /// The device's fixes, read while the returned stream is listened to.
  ///
  /// Listening asks the native reader to read at [rate], and to keep reading with the screen off
  /// where [backgroundUpdates] is true, and not to where it is false, then starts the platform's
  /// updates; cancelling stops them. The reader keeps reading with the screen off only where the
  /// app declares the platform's background location mode, and otherwise refuses: the stream then
  /// reports a [LocationException] of kind `backgroundUndeclared`, and goes on with the fixes read
  /// while the app is in use. Where the app declares no background audio mode, `audio` under
  /// iOS's `UIBackgroundModes`, whether it reads with the screen off or not, the stream reports a
  /// [LocationException] of kind `audioUndeclared`, after `backgroundUndeclared` where both are
  /// missing, since a voice is mute with the screen off, and goes on. Each failure the reader meets
  /// is reported as a [LocationException], but a position the platform cannot fix yet, which it
  /// keeps trying to fix, and a failure of the channel as the [PlatformException] it raised; the
  /// fixes go on after each.
  ///
  /// Every stream this returns shares the one native reader, so the latest listened to names the
  /// rate it reads at and whether it reads with the screen off.
  Stream<LocationFix> fixes({
    LocationRate rate = LocationRate.navigation,
    bool backgroundUpdates = false,
  }) {
    _ensureOpen('fixes');
    final controller = StreamController<LocationFix>();
    controller.onListen = () {
      _listen(controller, rate: rate, backgroundUpdates: backgroundUpdates);
    };
    controller.onCancel = () => _cancel(controller);
    return controller.stream;
  }

  /// Ends the reader: every stream [fixes] returned ends, which stops the platform's updates, and
  /// [subscribe]'s stream ends.
  ///
  /// [state] stays as it was.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    final readers = Map.of(_readers);
    _readers.clear();
    for (final MapEntry(key: controller, value: reader) in readers.entries) {
      unawaited(reader.cancel());
      unawaited(controller.close());
    }
    unawaited(_states.close());
  }

  void _listen(
    StreamController<LocationFix> controller, {
    required LocationRate rate,
    required bool backgroundUpdates,
  }) {
    if (_closed) {
      unawaited(controller.close());
      return;
    }
    // Sent before the stream is listened to, so the reader knows the rate it reads at and whether
    // to read with the screen off before it starts.
    unawaited(_askForRate(controller, rate));
    unawaited(_askForBackground(controller, enabled: backgroundUpdates));
    _readers[controller] = _events.listen(
      (event) => _receive(controller, event),
      onError: controller.addError,
    );
  }

  Future<void> _cancel(StreamController<LocationFix> controller) async {
    await _readers.remove(controller)?.cancel();
  }

  Future<void> _askForRate(
    StreamController<LocationFix> controller,
    LocationRate rate,
  ) async {
    try {
      await _api.setRate(switch (rate) {
        LocationRate.navigation => LocationRateMessage.navigation,
        LocationRate.walking => LocationRateMessage.walking,
      });
    } on PlatformException catch (error, stackTrace) {
      if (!controller.isClosed) controller.addError(error, stackTrace);
    }
  }

  Future<void> _askForBackground(
    StreamController<LocationFix> controller, {
    required bool enabled,
  }) async {
    try {
      final outcome = await _api.setBackgroundUpdates(enabled);
      final failures = switch (outcome) {
        BackgroundUpdatesMessage.off ||
        BackgroundUpdatesMessage.on => const <LocationExceptionKind>[],
        BackgroundUpdatesMessage.refused => const [
          LocationExceptionKind.backgroundUndeclared,
        ],
        BackgroundUpdatesMessage.onWithoutAudio => const [
          LocationExceptionKind.audioUndeclared,
        ],
        BackgroundUpdatesMessage.refusedWithoutAudio => const [
          LocationExceptionKind.backgroundUndeclared,
          LocationExceptionKind.audioUndeclared,
        ],
      };
      for (final kind in failures) {
        if (!controller.isClosed) controller.addError(LocationException(kind));
      }
    } on PlatformException catch (error, stackTrace) {
      if (!controller.isClosed) controller.addError(error, stackTrace);
    }
  }

  void _receive(
    StreamController<LocationFix> controller,
    LocationEventMessage event,
  ) {
    switch (event) {
      case LocationFixEvent(:final accuracyMeters?) when accuracyMeters < 0:
        // A fix Core Location marks invalid, by a negative accuracy, places nobody: the platform
        // reports a valid one next, so it is dropped rather than followed.
        return;
      case LocationFixEvent(
        :final longitude,
        :final latitude,
        :final accuracyMeters,
      ):
        controller.add(
          LocationFix(
            position: List<double>.unmodifiable([longitude, latitude]),
            accuracyMeters: accuracyMeters,
          ),
        );
      case LocationStandingEvent(:final standing):
        _hold(_standingOf(standing));
      case LocationFailureEvent(:final failure, :final detail):
        // A position the platform cannot fix yet, indoors, has no kind: the platform keeps trying,
        // and Apple's documentation says to ignore it, as `sdk-swift` does.
        if (_failureOf(failure) case final kind?) {
          controller.addError(LocationException(kind, detail: detail));
        }
    }
  }

  void _hold(LocationStanding standing) {
    if (_closed || standing == _state) return;
    _state = standing;
    _states.add(standing);
  }

  void _ensureOpen(String command) {
    if (_closed) throw StateError('PlatformLocation.$command after close');
  }
}

LocationStanding _standingOf(
  LocationStandingMessage message,
) => LocationStanding(
  authorization: switch (message.authorization) {
    LocationAuthorizationMessage.notDetermined =>
      LocationAuthorization.notDetermined,
    LocationAuthorizationMessage.restricted => LocationAuthorization.restricted,
    LocationAuthorizationMessage.denied => LocationAuthorization.denied,
    LocationAuthorizationMessage.whenInUse => LocationAuthorization.whenInUse,
    LocationAuthorizationMessage.always => LocationAuthorization.always,
  },
  accuracy: switch (message.accuracy) {
    LocationAccuracyMessage.full => LocationAccuracy.full,
    LocationAccuracyMessage.reduced => LocationAccuracy.reduced,
  },
);

/// The kind of failure [message] names, or `null` for a position the platform cannot fix yet,
/// which is no failure to tell.
LocationExceptionKind? _failureOf(LocationFailureMessage message) =>
    switch (message) {
      LocationFailureMessage.noProvider => LocationExceptionKind.noProvider,
      LocationFailureMessage.permissionRevoked =>
        LocationExceptionKind.permissionRevoked,
      LocationFailureMessage.providerDisabled =>
        LocationExceptionKind.providerDisabled,
      LocationFailureMessage.platformFailed =>
        LocationExceptionKind.platformFailed,
      LocationFailureMessage.locationUnknown => null,
    };
