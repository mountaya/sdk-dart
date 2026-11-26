/// The elements plugin's channel, declared once: Pigeon prints its Dart, Swift and Kotlin sides
/// from this file (SPEC.md section 3), in their platform-channel form alone.
///
/// Each message carries values: where the app stands on location access, a fix with its accuracy,
/// the time zone the device keeps, an address to open with whether an app opened it, the header
/// rules MapLibre's requests are sent under, and the answers those requests got. The native sides
/// read the platform and decide nothing (SPEC.md section 8).
///
/// Printed from the package's directory with `dart run pigeon --input pigeons/messages.dart`.
library;

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'mountaya_elements_flutter',
    dartOut: 'lib/src/seams/pigeon/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/com/mountaya/flutter/elements/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.mountaya.flutter.elements'),
    swiftOut:
        'ios/mountaya_elements_flutter/Sources/mountaya_elements_flutter/Messages.g.swift',
  ),
)
/// Whether the app may read the device's location, as the platform states it: never asked,
/// restricted by a policy the reader cannot change, refused, granted while the app is in use, or
/// granted always.
enum GeolocationAuthorizationMessage {
  notDetermined,
  restricted,
  denied,
  whenInUse,
  always,
}

/// How precisely the app may read the device's location: at full accuracy, or only
/// approximately.
enum GeolocationAccuracyMessage { full, reduced }

/// Where the app stands on location access: whether it may read a location, and how precisely.
class GeolocationStandingMessage {
  GeolocationStandingMessage({
    required this.authorization,
    required this.accuracy,
  });

  /// Whether the app may read the device's location.
  GeolocationAuthorizationMessage authorization;

  /// How precisely it may read it.
  GeolocationAccuracyMessage accuracy;
}

/// A fix the platform holds or made: the position in degrees, how far from it the device may
/// stand in meters where the platform states it, and how long ago the platform made it.
class GeolocationReadingMessage {
  GeolocationReadingMessage({
    required this.longitude,
    required this.latitude,
    this.accuracyMeters,
    required this.ageMilliseconds,
  });

  /// The longitude, in degrees.
  double longitude;

  /// The latitude, in degrees.
  double latitude;

  /// How far from the position the device may stand, in meters, or null where the platform
  /// states nothing; negative where the platform marks the fix invalid, as Core Location does,
  /// which Dart reads as no fix.
  double? accuracyMeters;

  /// How long ago the platform made the fix, in milliseconds.
  int ageMilliseconds;
}

/// What asking the platform for one fix ended with: a fix, no permission to read one at full
/// accuracy, or none found.
enum GeolocationOutcomeMessage { located, denied, unavailable }

/// What asking the platform for one fix answered: the outcome, and the fix where there is one.
class GeolocationAnswerMessage {
  GeolocationAnswerMessage({required this.outcome, this.reading});

  /// What the request ended with.
  GeolocationOutcomeMessage outcome;

  /// The fix, where the outcome is `located`.
  GeolocationReadingMessage? reading;
}

/// The device's geolocation for the map.
///
/// It never asks for location access.
@HostApi()
abstract class GeolocationHostApi {
  /// Reads where the app stands on location access, without asking the reader anything.
  GeolocationStandingMessage readStanding();

  /// The newest fix the platform holds, while the app may read one at full accuracy, or null.
  GeolocationReadingMessage? lastReading();

  /// Asks the platform for one fix, answering once it settles.
  ///
  /// Requests made while one is pending settle with it.
  @asyncCallback
  GeolocationAnswerMessage requestReading();

  /// Stops asking for a fix, settling every pending request as unavailable.
  void cancelReading();
}

/// The time zone the device keeps, which Dart hands `formatDateTime` and cannot read itself: a Dart
/// `DateTime` knows UTC and an offset, never a zone's name.
///
/// The platform reads it and decides nothing.
@HostApi()
abstract class TimeZoneHostApi {
  /// The IANA name of the time zone the device keeps now, such as `Europe/Paris`, read afresh at
  /// each call, or null where the platform names none.
  String? readTimeZone();
}

/// The device's way of opening an address, in the app it opens that kind of address in.
///
/// Dart has read the address and chosen to open it, and the platform decides nothing about it.
@HostApi()
abstract class LinkHostApi {
  /// Asks the platform to open [url] in the app it opens it in, answering whether an app took it.
  @asyncCallback
  bool openUrl(String url);
}

/// A rule MapLibre's request hook applies to every request MapLibre makes for itself: a request
/// whose address the regular expression [pattern] finds is given [headers], each set over a header
/// of its name the request already carries, or, where the rule [blocks], is never sent.
///
/// A pattern the platform cannot read finds no address.
class MapHeaderRuleMessage {
  MapHeaderRuleMessage({
    required this.pattern,
    required this.headers,
    required this.blocks,
  });

  /// The regular expression, as the platform reads one, a request's address is searched with.
  String pattern;

  /// The headers a request it finds is given, by name.
  Map<String, String> headers;

  /// Whether a request it finds, among the rules of the map whose rules win the request, is never
  /// sent: the hook fails it before it touches the network, and hears it as a request that reached
  /// no answer.
  ///
  /// Dart's renderer blocks the requests to the Tile API while the client's credential cannot be
  /// read.
  bool blocks;
}

/// An answer the hook heard to a request MapLibre made for itself: the address the request went
/// to, the status the answer carried, or null where the request reached no answer, the map whose
/// rules gave the request its headers with the number of the credential they gave, and the credit
/// a TileJSON the answer held states.
class MapAnswerMessage {
  MapAnswerMessage({
    required this.url,
    this.status,
    this.map,
    this.credential,
    this.attribution,
  });

  /// The address MapLibre asked for, whatever redirect the request followed: on iOS, where the
  /// answer and the failure name the address the last redirect led to, the one the hook kept beside
  /// the request.
  String url;

  /// The answer's HTTP status, or null where none came.
  int? status;

  /// The number of the map of this engine whose rules gave the request its headers at its last hop,
  /// or null where none of the engine's maps did or the platform did not keep which: on Android the
  /// rules its last hop went out on the network under, and on iOS those `willSend` or the last
  /// redirect applied.
  int? map;

  /// The number of the client's headers, its credential among them, those rules gave, as
  /// `setRules` handed it, or null where [map] is.
  int? credential;

  /// The credit of a TileJSON the answer held, an answer of 200 to 299 whose body, read up to 256
  /// KiB where its type names JSON or it opens with `{`, is a JSON object naming its `tilejson`
  /// version and a non-empty string `attribution`, which this is; null for every other answer.
  ///
  /// An answer carrying one is handed to every engine one of whose maps holds the hook, whatever
  /// address its maps asked to hear: a style names its sources' TileJSONs, which no map knows
  /// before the style loads.
  String? attribution;
}

/// MapLibre's one request hook, which the native side holds for the process: interceptors on the
/// client MapLibre fetches with on Android, and the delegate of its network configuration on iOS.
///
/// Every live map holds it under a number of its own, in every Flutter engine of the process, and a
/// request is given the headers of the map that held it last among those one of whose rules finds
/// its address. It applies the rules Dart hands it and reports what it hears; Dart decides what
/// both mean.
@HostApi()
abstract class MapRequestHostApi {
  /// Has the map numbered [map] hold the hook with [rules], applied in order to every request the
  /// map's rules win, a later rule's header set over an earlier one's and a request any rule
  /// finding it blocks never sent, and [reported], the regular expressions of the addresses whose
  /// answers of 200 to 299, or 304, are reported beside every answer of 400 or more, every request
  /// that reached no answer where the platform hears one, and every answer holding a TileJSON's
  /// credit.
  ///
  /// [credential] is the number Dart gave the client's headers the rules give, its credential among
  /// them, which each answer to a request the rules gave its headers carries back. A map holding
  /// the hook for the first time holds it last, and the hook is made MapLibre's as it does, built
  /// on what MapLibre fetched with before; a map that holds it already keeps its place.
  void setRules(
    int map,
    int credential,
    List<MapHeaderRuleMessage> rules,
    List<String> reported,
  );

  /// Lets go of the hook for the map numbered [map].
  ///
  /// Where no map of the process holds it any more, MapLibre is given back what it fetched with
  /// before the first map held it, and no rule is applied.
  void release(int map);

  /// Lets go of the hook for every map this engine's Dart side held, as a Dart side starting
  /// afresh, after a hot restart, asks before its first map holds it.
  void releaseAll();
}

/// What MapLibre's request hook heard, told at most once a frame to each Flutter engine one of
/// whose maps holds it.
@FlutterApi()
abstract class MapRequestFlutterApi {
  /// Hands Dart the answers the hook heard since it last told any, in the order it heard them:
  /// every failure, and every answer of 200 to 299, or 304, to an address one of the engine's maps
  /// asked to hear.
  ///
  /// A request MapLibre withdrew is no answer, and is never among them. It is sent with a callback
  /// rather than awaited, so the native sides take no coroutine library.
  @asyncCallback
  void answered(List<MapAnswerMessage> answers);
}
