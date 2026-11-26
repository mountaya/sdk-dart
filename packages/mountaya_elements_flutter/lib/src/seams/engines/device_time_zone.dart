import 'dart:async';

import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

import '../pigeon/messages.g.dart';

/// The zone value [withDeviceTimeZone] states the device's time zone under.
final Object _statedTimeZone = Object();

/// The time zone the device keeps, as the tz database's IANA name the platform
/// reports, such as `Europe/Paris`: the one fact of the reader's clock a Dart
/// app cannot read itself, since a `DateTime` knows UTC and an offset and never
/// a zone's name.
///
/// It is what an app hands `formatDateTime` to write an instant in the reader's
/// own time.
///
/// ```dart
/// final zone = await deviceTimeZone();
/// final departure = zone == null
///     ? null
///     : formatDateTime(leaves, 'fr-FR', zone, timeLength: .short);
/// ```
///
/// It is read over the plugin's native side, `TimeZone.autoupdatingCurrent`
/// on iOS and `TimeZone.getDefault()` on Android, as `sdk-swift` and
/// `sdk-kotlin` leave an app to read it in one line, and afresh each time it
/// is asked, since a traveller crosses zones and the device moves its clock
/// with them. It answers `null` where the platform names no zone, or where no
/// native side answers, as under `flutter test`, and throws nothing: an app
/// writes no moment there, as `MapView`'s readout leaves each moment out,
/// rather than write it in another zone. It decides nothing about the name,
/// and `formatDateTime` reads a link the tz database keeps as the zone it
/// names.
///
/// Inside a zone [withDeviceTimeZone] runs, it answers the time zone that
/// zone states instead, so a test never reads the machine's.
Future<String?> deviceTimeZone() async {
  if (Zone.current[_statedTimeZone] case (final String? stated,)) {
    return stated;
  }
  try {
    final name = await TimeZoneHostApi().readTimeZone();
    return name == null || name.isEmpty ? null : name;
  } on PlatformException {
    return null;
  }
}

/// Runs [body] in a zone where [deviceTimeZone] answers [timeZone], `null`
/// standing for a device that names none, and returns what [body] returns:
/// the test double of the device's time zone, which an app's tests state as
/// this package's own do.
@visibleForTesting
R withDeviceTimeZone<R>(String? timeZone, R Function() body) =>
    runZoned(body, zoneValues: {_statedTimeZone: (timeZone,)});
