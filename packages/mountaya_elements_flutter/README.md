# mountaya_elements_flutter

Mountaya's map and elements for Flutter on Android and iOS. `MapView` draws the state a
`MapEngine` holds over [MapLibre Native](https://maplibre.org), through `maplibre_gl`, every layer
ranked as the contract ranks it and every tile fetched with your client's credential, with its
controls and panels, a search box, and an itinerary's elevation profile, its tables and a place's
card. Each widget renders a headless engine, so a screen of your own reads the same state.

It is for a Flutter app that shows a map: it depends on no speech engine, so a map that follows no
route links none. It is one of the five packages of Mountaya's Dart SDK, published together at one
version.

## Install

```sh
flutter pub add mountaya_client mountaya_geo mountaya_elements_flutter
```

## An example

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b'),
  language: 'fr',
);
// Your State makes the engine and closes it in dispose: the view never closes it.
final map = MapEngine(mountaya);
await map.setTerrain();
await map.setItinerary(
  'itn_4e5f',
  fit: const CameraFit(padding: PixelPadding.all(48)),
);
final screen = MountayaScope(
  statement: const ElementsScopeStatement(language: rest_schema.Language.fr),
  child: Stack(
    children: [
      MapView(engine: map),
      MapControls(
        map: map,
        zoom: true,
        compass: true,
        geolocate: true,
        layers: true,
      ),
    ],
  ),
);
```

The engine names no Flutter or MapLibre type, so it runs on Flutter's host runner, and in your
tests `ScriptedMapSurface` draws it nowhere; under `flutter test`, `MapView` draws on it. Each
engine reads as a `ValueListenable` through `asValueListenable()`. The widgets draw with Flutter's
widgets library and the contract's design tokens, never a Material or Cupertino theme, in the words
and colours of the `MountayaScope` above them.

A map reads its organization once per publishable key and Map Studio API origin as `MapView` first
draws it, for the watermark alone: the Mountaya watermark stands in the top-left corner of the
map's safe area, below the status bar of a map drawn full bleed, unless the organization holds
white label, nothing of the SDK's own lays over it, and every control flag keeps its fixed default
where you state none. A right-click or a long press opens a readout of the point, its
terrain read off the elevation tiles, which `MapView(readout: false)` turns off.

## Platforms

- Android and iOS. No web or desktop build is published.
- The app raises its iOS deployment target and its Android `minSdk` to the ones `maplibre_gl` asks
  for, since MapLibre Native builds for nothing older. On iOS the plugin is a Swift package, which
  Flutter builds by default, and a CocoaPods pod for an app that turned Swift Package Manager off.
- The app declares Mountaya's packages and not `maplibre_gl`, unless it reaches MapLibre's own
  controller through `MapView`'s `onReady`, and then within the range this package names.
- Locating never asks for location access: the app asks in its own flow, with
  `NSLocationWhenInUseUsageDescription` in its Info.plist and `ACCESS_FINE_LOCATION`, beside
  `ACCESS_COARSE_LOCATION`, in its Android manifest; until it holds them, a locate is refused as
  `denied`, as an approximate location is.
- MapLibre's own requests are given your client's credential, for its Tile API's origin alone,
  and the headers of the engine's `requestRules` by MapLibre's request hook, which the plugin's
  native side holds while a map shows: every live map holds its own rules, and a request takes
  those of the map shown last among the maps whose rules find its address, so two maps on one
  origin send the credential of the one shown last. A redirect is given the rules of its own
  address alone and carries no credential to another host, and the last map to go gives MapLibre
  back what it fetched with before. The app sets none of `maplibre_gl`'s HTTP settings, which would
  take the hook off: on Android an app with an `OkHttpClient` of its own hands it to
  `MountayaElementsPlugin.okHttpClient`, and on iOS a network delegate the app set on MapLibre is
  kept and handed every call first, an app's pinning, cache and timeouts going in MapLibre's
  `sessionConfiguration`, since a session the delegate answers itself leaves the map's requests
  unsigned. A failed request and a refusal of access are told by the engine's `events()`.
- A credit's link and a place's link open in the app the device opens them in through the plugin's
  own native side, so the app adds no plugin to open them.
- `deviceTimeZone()` answers the IANA name of the time zone the device keeps, such as
  `Europe/Paris`, through the same native side, which a Dart `DateTime` cannot name: hand it to
  `formatDateTime`, and where it answers `null` write no moment, never one in UTC or in a zone of
  your own, as the map's readout leaves its moment out.

The repository's `README.md`, at <https://github.com/mountaya/sdk-dart>, documents the map in
full: its content, the camera, events and tests, the controls and panels, the search, and the
elevation profile and tables.

## Licence

Published under the Mountaya SDK License, version 1.0, in [LICENSE](LICENSE), with a French
translation in [LICENCE.fr.txt](LICENCE.fr.txt); where the two differ, the English text prevails.
The licence is source-available, not open source: you may read the code and ship it inside your own
application, in conjunction with the Mountaya services and for as long as an agreement with
Mountaya is in force. `maplibre_gl` and MapLibre Native are each under their own BSD licence, and
the glyphs the widgets draw hold the markup of icons from [Lucide](https://lucide.dev), under the
ISC and MIT licences [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) carries.
