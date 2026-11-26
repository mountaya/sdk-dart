import 'dart:async';

import '../contracts/location_exception.dart';
import '../contracts/location_fix.dart';
import '../contracts/location_rate.dart';
import '../contracts/location_source.dart';
import '../contracts/location_standing.dart';
import 'platform_location.dart';
import 'report_dropped_failure.dart';

/// The location source that states where the device is, from the platform's location services, at
/// the [rate] it is made with: by default every fix the platform reads for a navigation, a fix a
/// second from Android's satellite positioning and iOS's best accuracy for navigation; and for a
/// traveller on foot, [LocationRate.walking], fewer, one each 5 m at a walker's pace, which still
/// says each maneuver on time.
///
/// Two sources started at once share the plugin's one native reader, which reads at the rate of the
/// one started last.
///
/// It never asks for location access: the plugin's native side reads fixes only while the app
/// holds a permission to, at full accuracy, and starts reading the moment the app is granted one,
/// so the prompt, its wording and its moment stay the app's. A traveller who allowed only an
/// approximate location is read nowhere rather than kilometres away, and the source never asks for
/// more. The native side reads the permission again as the app resumes; an app that asks for it
/// while a navigation runs calls [recheckPermission] from its request's result.
///
/// [backgroundUpdates] asks the native side to keep reading with the screen off, which it does
/// only where the app declares the platform's background location mode: `location` under
/// `UIBackgroundModes` in the Info.plist, and on Android `ACCESS_BACKGROUND_LOCATION` or a
/// foreground service of type `location`, which the app runs itself. Where the app declares
/// neither, the request is refused, since the platform would end the app, `onError` is told a
/// [LocationException] of kind `LocationExceptionKind.backgroundUndeclared` as the source starts, and the
/// fixes go on while the app is in use. A navigation that says each maneuver aloud with the screen
/// off needs the audio too, which iOS refuses an app in the background that declares no `audio`
/// under `UIBackgroundModes`: a source started with background updates on an app that declares no
/// `audio` tells `LocationExceptionKind.audioUndeclared` as it starts, after `backgroundUndeclared` where
/// both are missing, and reads on. An app that says nothing aloud needs no `audio` mode, and may
/// let it pass.
///
/// Each failure of the native reader is told to the `onError` the source was made with alone, as a [LocationException] whose
/// `kind` says which: no satellite positioning to read, `LocationExceptionKind.noProvider`; location
/// access revoked, `LocationExceptionKind.permissionRevoked`, on Android as the reader starts and on iOS
/// as the location services refuse it while they read; the device's location turned off,
/// `LocationExceptionKind.providerDisabled`, told once each time it goes off; on iOS each other error the
/// location services report, `LocationExceptionKind.platformFailed`; and the two kinds of background
/// updates above. A position iOS cannot fix yet, indoors, is never told: the location services keep
/// trying, and Apple's documentation says to ignore it. The reader goes on after each failure: a
/// recheck asks the platform again, and fixes resume once it hands them again. A channel's failure
/// is told as the `PlatformException` it raised.
///
/// With no `onError`, every failure is dropped, as both native SDKs drop it, with no error in the
/// zone and no throw, and a change of location access still shows in [subscribe]; a debug build
/// writes each one dropped to the console once. A fix the engine refuses names no place, which the
/// native side never reports, and is dropped.
///
/// The app that made it closes it, which stops the native reader.
final class DeviceLocationSource extends LocationSource {
  /// Creates a source over the plugin's native reader, reading at [rate], with the screen off
  /// where [backgroundUpdates] is true, and telling [onError] each failure of the reader.
  DeviceLocationSource({
    this.rate = LocationRate.navigation,
    this.backgroundUpdates = false,
    this._onError,
  }) : _platform = PlatformLocation();

  /// How often the native reader reads the device, and how far it lets the traveller move between
  /// two fixes: every fix the platform reads for a navigation by default.
  final LocationRate rate;

  /// Whether the native reader keeps reading with the screen off, where the app declares the
  /// platform's background location mode.
  final bool backgroundUpdates;

  /// Called with each failure while the source is started: a [LocationException] for the reader's
  /// own and for a request of the app's the platform refuses, or a `PlatformException` for the
  /// channel's.
  ///
  /// With `null`, each is dropped, and a debug build writes it to the console once.
  final void Function(Object error)? _onError;

  final PlatformLocation _platform;
  StreamSubscription<LocationFix>? _fixes;

  /// Where the app stands on location access as last read, or `null` before any read: by
  /// [recheckPermission], and as the native reader tells each change while the source is started.
  LocationStanding? get standing => _platform.state;

  /// Each change of [standing], in order.
  ///
  /// It ends with [close].
  Stream<LocationStanding?> subscribe() => _platform.subscribe();

  /// Begins stating the device's positions, once the app holds the permission to read them at
  /// full accuracy.
  ///
  /// Starting a source that is started does nothing.
  @override
  void start(void Function(List<double> position) deliver) {
    if (_fixes != null || _platform.isClosed) return;
    void receive(LocationFix fix) {
      try {
        deliver(fix.position);
      } on ArgumentError {
        // A fix the native side reports names a place, so none is refused; one that did not is
        // dropped.
      }
    }

    final fixes = _platform.fixes(
      rate: rate,
      backgroundUpdates: backgroundUpdates,
    );
    _fixes = switch (_onError) {
      final told? => fixes.listen(receive, onError: told),
      // Dropped where no one is told, as both native SDKs drop it, and written once in a debug
      // build, so a developer who forgot onError sees what the app missed.
      null => fixes.listen(
        receive,
        onError: (Object error) =>
            reportDroppedFailure('DeviceLocationSource', error),
      ),
    };
  }

  /// Ends the positions, which stops the native reader where nothing else reads it.
  @override
  void stop() {
    final fixes = _fixes;
    _fixes = null;
    if (fixes != null) unawaited(fixes.cancel());
  }

  /// Reads where the app stands on location access again, and has the native reader start or stop
  /// as it now allows, for an app that just asked the traveller for location access.
  ///
  /// It completes with the standing read, or with the channel's failure. A recheck after [close]
  /// throws a [StateError].
  Future<LocationStanding> recheckPermission() => _platform.recheckPermission();

  /// Stops the positions and ends the source: [subscribe]'s stream ends, and a later [start] states
  /// nothing.
  ///
  /// [standing] stays as it was.
  ///
  /// Closing twice does nothing more.
  void close() {
    stop();
    _platform.close();
  }
}
