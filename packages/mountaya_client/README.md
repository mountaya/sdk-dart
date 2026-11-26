# mountaya_client

Mountaya's client for Dart and Flutter: the Map Studio API, the Tile API and the GraphQL Data API,
every operation printed from the contract, holding every transport rule the contract states:
credentials and the session lifecycle, retries, idempotency keys, conditional writes, the error
ladder, dates, pagination, event streams and field selection.

It is pure Dart, so a Flutter app on Android or iOS takes it, and so does a Dart server or
command-line tool, which resolves no Flutter. It is the core of the client, one of the five packages
of Mountaya's Dart SDK, published together at one version: `mountaya_admin` adds what only a
server that manages an organization, mints session tokens or receives webhooks needs,
`mountaya_geo` decides what its data means, `mountaya_navigation_flutter` follows its routes, and
`mountaya_elements_flutter` draws its maps.

## Install

```sh
dart pub add mountaya_client
```

A Flutter app runs `flutter pub add mountaya_client`, beside the other Mountaya packages it uses,
each at the same version.

## A first call

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
  language: 'fr',
);

// A Map Studio API operation, named by the contract's `operationId`.
final itinerary = await client.studio.itineraries.getItinerary(
  itinerary_id: 'itn_4e5f',
);
print('${itinerary.data.name} ${itinerary.requestId}');

// A Data API operation, its document narrowed to the fields it selects.
final places = await client.data.geocode(
  input: data_schema.GeocodeInput(query: 'Chamonix'),
  select: {
    'places': {'name': true},
  },
);
print(places.places?.firstOrNull?.name);

try {
  await client.studio.zones.getZone(zone_id: 'zon_8c9d');
} on NotFoundException catch (failure) {
  print('gone ${failure.requestId}');
}
await client.close();
```

`Mountaya` is the one type that reaches the network, and is closed by whoever made it. An operation
hangs where the contract files it, `client.studio`, `client.agent`, `client.tiles` and
`client.data`, and `client.admin` once a server imports `mountaya_admin`; each returns a `Future`,
or a `Stream` for an event stream and for the `walk…`
method beside each paged listing. The contract's types live in `rest_schema.dart`,
`data_schema.dart` and `tile_schema.dart`, each imported under a prefix. Every error is a
`MountayaException`, the class an answer raises its row of the contract's ladder, and a call is
withdrawn by the `AbortSignal` its `RequestOptions` carries.

## Platforms

- Flutter on Android and iOS, and the Dart VM, where a server or a command-line tool runs. No web
  or desktop build is published.
- `SecretCredential` is declared on the Dart VM alone: the barrel reaches it through a conditional
  export that leaves it out of every Flutter build, so a secret key never ships in an app.
  `mountaya_admin`'s `constructWebhookEvent` is held the same way.
- Every request leaves through `package:http`'s `Client`: an `IOClient` over `dart:io`, one every
  client you hand none shares and keeps connections open two minutes on, unless you hand one, such
  as `CupertinoClient` or `CronetClient` for the operating system's stack, or `MockClient` in a
  test. Time is read through `package:clock`, so a test drives retries and the
  session's schedule with `fake_async`.

The repository's `README.md`, at <https://github.com/mountaya/sdk-dart>, documents the rest:
credentials and the session engine, writes, errors and retries, lists, streams and the Data API,
minting sessions and receiving webhooks with `mountaya_admin`, and testing your own code.

## Licence

Published under the Mountaya SDK License, version 1.0, in [LICENSE](LICENSE), with a French
translation in [LICENCE.fr.txt](LICENCE.fr.txt); where the two differ, the English text prevails.
The licence is source-available, not open source: you may read the code and ship it inside your own
application, in conjunction with the Mountaya services and for as long as an agreement with
Mountaya is in force.
