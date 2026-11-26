import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:meta/meta.dart';

/// The tag the platform reports for a locale that names no language.
const String _undetermined = 'und';

/// The zone value [withDeviceLanguage] states the device's language under.
final Object _statedLanguage = Object();

/// The language the device's reader prefers first, as a language tag such as
/// `fr-CH`, or `null` where the platform names none: the first of the locales
/// Flutter's platform dispatcher reports, read each time it is asked, as
/// `sdk-swift` reads `Locale.preferredLanguages` and `sdk-kotlin`
/// `Locale.getDefault()`.
///
/// A map reads it for its labels alone, and only where neither the app nor
/// the client names a language (SPEC.md section 8). No request carries it: a
/// client that names no language sends `Accept-Language: *`, so what the
/// Tile API answers follows the client's configuration and never the
/// device's.
///
/// Inside a zone [withDeviceLanguage] runs, it answers the language that zone
/// states instead, so a test never reads the machine's.
String? deviceLanguage() {
  if (Zone.current[_statedLanguage] case (final String? stated,)) {
    return stated;
  }
  final tag = PlatformDispatcher.instance.locale.toLanguageTag();
  return tag == _undetermined ? null : tag;
}

/// Runs [body] in a zone where [deviceLanguage] answers [language], `null`
/// standing for a device that names none, and returns what [body] returns.
@visibleForTesting
R withDeviceLanguage<R>(String? language, R Function() body) =>
    runZoned(body, zoneValues: {_statedLanguage: (language,)});
