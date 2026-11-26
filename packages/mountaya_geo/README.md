# mountaya_geo

What Mountaya decides about its data, as pure Dart: the contract's geo layer. Distances and units,
formatted values in the language you name, the elevation profile and its chart, the itinerary's
tables and a place's card, the camera, the map's layers, paint and icons, the elements' words,
colours and glyphs, the search and its engine, and navigation's rules, with the `NavigationEngine`
interface, `RouteFollowingEngine`, the machine every engine follows a route on, and
`ScriptedNavigationEngine` for an app's tests. It calls nothing.

It is for any Dart code that reads Mountaya's data and states it to a person: a Flutter app drawing
a screen of its own, a server computing routes or a build step drawing elevation charts. It is one
of the five packages of Mountaya's Dart SDK, published together at one version, and
`mountaya_elements_flutter`'s widgets and `mountaya_navigation_flutter`'s engine are built on it,
so a screen of your own reads the same figures and words as theirs.

## Install

```sh
dart pub add mountaya_client mountaya_geo
```

Geo's values are `mountaya_client`'s wire types, so the two are added together; a Flutter app runs
`flutter pub add` with the same names.

## An example

```dart
import 'package:mountaya_geo/mountaya_geo.dart';

// A rule is a function over the wire's own values: a position is [longitude, latitude].
final line = [
  [6.8652, 45.9237],
  [6.8752, 45.9287],
  [6.9271, 45.9682],
];
// A value is written for its reader, in their language and their units, never the device's.
const units = UnitPreferences(language: 'fr-FR');
print(formatDistance(routeLengthMeters(line), units));

// The machine every navigation engine runs on, following a route with the positions you hand it.
final navigation = RouteFollowingEngine<String>(
  route: (destination, signal) async => NavigationRoute(line: line),
);
navigation.start('Refuge du Couvercle');
await navigation.subscribe().firstWhere(
  (state) => state.status == NavigationStatus.navigating,
);
navigation.setPosition(line[1]);
print(formatDistance(navigation.state.progress?.toArrival.distance, units));
navigation.close();
```

Every rule is a top-level function, named as the contract's other SDKs name it, and answers the same
numbers and words they do for the same input: the contract's fixtures prove each one. Every engine
has one shape, `Engine`: `state` read synchronously, `subscribe()` a broadcast `Stream` of every change,
and `close()`, called by whoever made it. Data reaches an engine through a function you wire to your
client in one line, a `SearchFetch` or a `NavigationRouteSource`, so Geo never names `Mountaya`.

## Platforms

- Flutter on Android and iOS, and the Dart VM. No web or desktop build is published.
- A number, a date and a time of day are written through `package:intl` with the locale you
  pass, never the device's, and Geo loads the date symbols it needs itself. A date is written in
  the Gregorian calendar, whatever calendar the locale keeps, and a service's name is sorted by a
  fold that orders the elements' words as a locale's collator does, since Dart carries no collator.
- Time is read through `package:clock` and waited on with `dart:async`'s `Timer`, so a test drives
  an engine with `fake_async`.

The repository's `README.md`, at <https://github.com/mountaya/sdk-dart>, documents the geo
layer, navigation, and the rules under the map's controls, its search, and the itinerary's profile
and tables.

## Licence

Published under the Mountaya SDK License, version 1.0, in [LICENSE](LICENSE), with a French
translation in [LICENCE.fr.txt](LICENCE.fr.txt); where the two differ, the English text prevails.
The licence is source-available, not open source: you may read the code and ship it inside your own
application, in conjunction with the Mountaya services and for as long as an agreement with
Mountaya is in force. The glyph sets hold the markup of icons from [Lucide](https://lucide.dev),
under the ISC licence, and the MIT licence for the icons Lucide derives from Feather:
[THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) carries both texts.
