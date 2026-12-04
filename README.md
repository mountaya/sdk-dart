# Mountaya Dart SDK

**Documentation: [docs.mountaya.com/en/sdks/dart](https://docs.mountaya.com/en/sdks/dart/)**, with
the guides, the quickstarts and [the API by capability](https://docs.mountaya.com/en/sdks/dart/reference/api/),
each name beside its TypeScript twin.

Mountaya's Dart SDK, for Flutter on Android and iOS, written against contract v0.10.0 of
[`mountaya/schemas`](https://github.com/mountaya/schemas). It is
five packages in one repository, published together at one version. Three are pure Dart, for
Flutter on Android and iOS and for the Dart VM, where a server or a command-line tool takes them:

- `mountaya_client`, the client for the Map Studio API, the Tile API and the GraphQL Data API,
  holding every transport rule the contract states: credentials and the session lifecycle,
  retries, idempotency keys, conditional writes, the error ladder, dates, pagination, event
  streams and field selection.
- `mountaya_admin`, the client's admin unit, which a server adds where it manages an organization,
  mints session tokens or receives webhooks: the `admin` group's operations, `postSession` among
  them, on the client you made, and, on the Dart VM, the verification of the webhook deliveries
  Mountaya sends. An app never needs it, and links none of it.
- `mountaya_geo`, what Mountaya decides about that data: distances and units, formatted values,
  the elevation profile and its chart, the itinerary's tables and a place's card, the camera, the
  map's layers and icons, the elements' words, colours and glyphs, the search and its engine, and
  navigation's rules, with the `NavigationEngine` interface, the machine every engine follows a
  route on, and a scripted engine for an app's tests. It calls nothing.

Two are Flutter plugins, for Android and iOS:

- `mountaya_navigation_flutter`, the engine a Flutter app navigates with: `DeviceNavigationEngine`,
  written in Dart over Geo's machine, which reads the device's location and says each maneuver
  aloud in your words. It calls nothing either: the route comes from your own client.
- `mountaya_elements_flutter`, how an app shows it: the map's state and its engine, and `MapView`,
  a map over [MapLibre Native](https://maplibre.org) through `maplibre_gl` whose own requests carry
  your client's credential, with its controls, its panels, a search box, and an itinerary's
  elevation profile, its tables and a place's card.

No web or desktop build is published: a Flutter web or desktop app gets nothing from this SDK, and
a web page is `sdk-typescript`'s. [SPEC.md](SPEC.md) is what the SDK is and will be, and
[AGENTS.md](AGENTS.md) the rules a change to it is held to.

## Install

Each release is published to pub.dev, the five packages at one version, each naming its siblings
at exactly that version. An app adds the packages it uses:

```sh
flutter pub add mountaya_client mountaya_geo mountaya_elements_flutter
```

A Dart server or command-line tool adds the pure packages it uses, and resolves no Flutter, no
MapLibre and no native code; `mountaya_admin`, the admin unit, is optional, for a server that
manages an organization, mints session tokens or receives webhooks:

```sh
dart pub add mountaya_client mountaya_geo
dart pub add mountaya_admin
```

| You build | You add | And never resolve |
| --- | --- | --- |
| A Flutter app that shows a map | `mountaya_client`, `mountaya_geo`, `mountaya_elements_flutter` | a speech engine |
| A Flutter app that follows routes and draws no map | `mountaya_client`, `mountaya_geo`, `mountaya_navigation_flutter` | `maplibre_gl` |
| A Flutter app that does both | `mountaya_client`, `mountaya_geo` and both Flutter packages | |
| A Dart server or command-line tool | `mountaya_client`, `mountaya_geo` | Flutter |
| A server that mints session tokens or receives webhooks | `mountaya_client`, `mountaya_admin` | Flutter |

No app resolves the admin unit, which no other package depends on: the `admin` group's operations
and webhook receiving are a server's, and an app that never names the unit links none of it.

An app declares Mountaya's packages and nothing else: never `maplibre_gl`, never Pigeon, and no
location or speech plugin, whose work the packages' own native sides do. The one exception is an
app that reaches MapLibre's own controller through `MapView`'s `onReady`: it declares `maplibre_gl`
too, within the range `mountaya_elements_flutter` names, and pub resolves the one copy both use.

These are the oldest Dart, Flutter, iOS and Android each package builds for, as its pubspec and a
plugin's build files name them, and pub, Xcode, CocoaPods and Gradle each name the one an app falls
short of:

| Package | Dart | Flutter | iOS | Android |
| --- | --- | --- | --- | --- |
| `mountaya_client`, `mountaya_admin`, `mountaya_geo` | 3.10 | none | none | none |
| `mountaya_navigation_flutter` | 3.12 | 3.44 | 14.0 | API level 24 |
| `mountaya_elements_flutter` | 3.12 | 3.44 | 15.5 | API level 24 |

`none` is no floor of the package's own: a pure package takes no Flutter and names no platform, so
it builds wherever the app's Flutter does, once that Flutter's Dart reaches the package's floor. The
pure packages' Dart floor is the release whose dot shorthands a credential is written with, and
`mise run test:floor` runs the consumers at each Dart and Flutter floor.
`mountaya_elements_flutter` takes `maplibre_gl`'s floors as its own, since the map is drawn by the
MapLibre Native that `maplibre_gl` builds on, and `mountaya_navigation_flutter` asks only what its
own platform calls need, so a navigation app with no map is not held to MapLibre's. On iOS each
plugin is a Swift package, which Flutter builds by default, and a CocoaPods pod for an app that
turned Swift Package Manager off.

What an app writes beside the dependency stays the app's: the location purpose strings and
permissions of an app that locates, and the background mode of one that navigates with the screen
off. [Navigation](#navigation) and [The map](#the-map) say which.

## A first call

```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
  language: 'fr',
);
final itinerary = await client.studio.itineraries.getItinerary(
  itinerary_id: 'itn_4e5f',
);
print('${itinerary.data.name} ${itinerary.status} ${itinerary.requestId}');
await client.close();
```

`Mountaya` is the one type that reaches the network. An operation hangs where the contract files
it: `client.studio.itineraries`, `client.agent.runs`, then `client.tiles` and `client.data`, and
`client.admin.organizations` on a server that imports `mountaya_admin`
([Credentials](#credentials)). Each method is named by the contract's `operationId`, verbatim, and
takes its path parameters as required named parameters named as the contract names them,
`itinerary_id:`, its query as one `query:` value and its body as one `body:` value, then
`idempotencyKey:` and `ifMatch:` where the operation takes them, and `options:`. Every method
returns a `Future`, but an event stream's and a listing's walk, which return a `Stream`. A client
is closed by whoever made it: `close()` ends its subscription to the session engine and its hold of
the HTTP client every client handed none shares.

The contract's types live in three libraries the barrel does not export, `rest_schema.dart`,
`data_schema.dart` and `tile_schema.dart`, each imported under a prefix, since many names exist on
more than one surface. Their names are the contract's, verbatim, `activity_id` included, and every
wire enum is an open vocabulary, an extension type with a constant per value, so a value a later
contract adds decodes in a build made before it. A constant is named by the member's words in
lowerCamelCase, the contract's own rule for every SDK: `tile_schema.TileLayerType.line`,
`data_schema.ActivitySlug.hikingAndTrail`, `rest_schema.TileSourceSize.size512` where a word starts
with a digit, and `data_schema.ManeuverType.continue_` where Dart reserves the word. A `format: date-time` value is a `DateTime` in
UTC. A web address, `format: uri` or the Data API's `URL`, is a `Url`, the text the answer sent,
never rewritten, even one with no scheme; it reads as the `String` it holds, and
`Uri.tryParse(url)` gives its parts where you need them. One you build for a request, such as
`Url('https://gateway.example.com/v1')`, is refused with `ConfigurationException` where it has no
scheme. A body larger than 256 KiB, or the `decodeOffIsolateAbove` you name, is decoded off the
calling isolate, so a large GeoJSON answer costs a Flutter app no frames.

A client is configured once: `language` rides every request as `Accept-Language`, and a client
given none sends `*`, which asks for no language in particular, never for the device's. Pass the
reader's own, `Localizations.localeOf(context).toLanguageTag()` in a Flutter app, to answer in it.
Every request also names the SDK that made it, `X-Mountaya-Client: mountaya-dart/<version>`, the
packages' own version, which no call sets and a call by its declaration may not name.

```dart
import 'package:mountaya_client/mountaya_client.dart';

// The contract tag this build speaks, and the digest of what it was printed from.
print('$schemaVersion $modelDigest');

// A client pointed at another environment, its Map Studio API at a staging origin.
final staging = Mountaya(
  credential: .publishable(key: 'pk_test_0a1b'),
  baseUrls: BaseUrls(rest: Uri.parse('https://api.staging.example.com')),
);
print(staging.baseUrls);
await staging.close();
```

`schemaVersion` is the contract tag a build speaks, `v0.10.0` for this one: every type and method was
printed from it, and it moves only when the packages are printed again from a later tag, apart from
the packages' own version, which `X-Mountaya-Client` names. `modelDigest` names the exact files it
was printed from, the contract's model and the elements' tables, as the contract's `modelDigest`,
which tells two builds printed between the same two tags apart; the SDK's conformance report carries
it too.

`baseUrls` points a client at another environment, a staging deployment or a proxy. Each surface's
origin is set on its own, `rest`, `tiles` and `data`, one left out stays Mountaya's, and an origin
may carry a path of its own, a proxy's prefix, which every request's path follows.

## Examples you can run

Trail, under [`examples/`](examples), is the one sample app every native SDK ships, the same app
in Dart, Swift and Kotlin, as the contract's `sdk/trail.yaml` describes it: a map with its controls
and a search box over it, an itinerary drawn and framed, its elevation profile and, dragged open,
its legs and its places, and navigation along the whole itinerary, said aloud, on the device's
positions or on a replay that walks the route. [`examples/trail`](examples/trail) is the Flutter
app, for Android and iOS, and [`examples/trail_session`](examples/trail_session) the session server
its search needs. Both are MIT-licensed, so you copy them into your own code freely, and the app
reaches the packages through their public libraries alone, as yours does.

### First, a publishable key

Trail reads its settings once, as it starts, from a `.env` file you copy from
`examples/trail/.env.example` and git ignores, and **`pk_…` in this README is a placeholder, not a
working key.** Yours comes from your organization's API keys page in the Mountaya dashboard; the
reference for what each kind of key reaches is at [docs.mountaya.com](https://docs.mountaya.com).
A key is its prefix followed by 32 lowercase hex characters, with nothing in between that names an
environment. A publishable key (`pk_…`) is the one an app carries. A **secret** key (`sk_…`) mints
session tokens and belongs on a server: no app reads it, and a Flutter build has no symbol to hold
one ([Credentials](#credentials)).

| Setting | Read by | The key's scopes it needs | What it does |
| --- | --- | --- | --- |
| `MOUNTAYA_PUBLISHABLE_KEY` | the app and the session server | `tiles`, `publishing`, `data` | Every request carries it: `tiles` draws the map, `publishing` reads an itinerary and `data` searches. It carries no `management`, since a session minted for it reaches the device. |
| `MOUNTAYA_ITINERARY_ID` | the app | `publishing` | A published itinerary your key reads, shown and followed in place of the demo. |
| `MOUNTAYA_SESSION_URL` | the app | `data` | Where the app asks for a session token, which search needs: the session server's, `http://localhost:8787/session` from the iOS simulator and `http://10.0.2.2:8787/session` from the Android emulator, or your own backend's. |
| `MOUNTAYA_SECRET_KEY` | the session server | none | Authenticates `postSession`, the one operation the server makes. It never reaches the app. |

With no publishable key, Trail shows a notice in place of the map and the search, and runs
everything that needs no network on its demo itinerary, Chamonix to La Floria: the profile, the
tables, and navigation on the replay. A map the API refuses the key for shows a notice of its own,
naming the `tiles` scope. With no session URL, search stays disabled and says why: the Data API
answers a publishable key only beside a session token.

The session server, `mise run trail:session`, is a Dart program on your machine. It reads
`MOUNTAYA_PUBLISHABLE_KEY` and `MOUNTAYA_SECRET_KEY` from your shell, refuses to start with a
sentence naming the one missing, and answers the app's `POST /session` on `127.0.0.1:8787` with the
session `postSession` mints for your key without `user_id`, so the secret key stays on your
machine.
The iOS simulator reaches it at `localhost`, and the Android emulator at `10.0.2.2`, the host's
loopback as the emulator sees it; Android lets a debug build send it plain HTTP, and a release
build none.

```sh
cp examples/trail/.env.example examples/trail/.env   # then fill in what you have
MOUNTAYA_PUBLISHABLE_KEY=pk_… MOUNTAYA_SECRET_KEY=sk_… mise run trail:session   # for search, in a shell of its own
cd examples/trail && flutter run --dart-define-from-file=.env
```

Trail navigates in the foreground alone: it asks for when-in-use location access only when you
press Start with Replay off, and it declares no background mode. An app of yours that navigates
with the screen off declares the platform's background location mode, `location` under
`UIBackgroundModes` in its `Info.plist`, with `audio` beside it for the voice, and on Android
`ACCESS_BACKGROUND_LOCATION` or a foreground service of type `location` it runs itself, then
builds `DeviceLocationSource(backgroundUpdates: true)`. [Navigation](#navigation) says what each
declaration does, and each is one a store's review reads.

## Credentials

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

// Your app's own call to your backend, which mints each session with its secret key and answers
// what `postSession` answers: the token, when it expires and the user it was minted for.
Future<rest_schema.Session> mintThroughYourBackend() =>
    throw UnimplementedError('ask your backend for a session');

// In an app: a publishable key, and a session token the engine keeps fresh through that call.
final sessions = SessionTokenEngine(mint: mintThroughYourBackend);
final app = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: .source(sessions)),
);

// For a visitor holding a share link: the share token replaces the key.
final visitor = Mountaya(credential: .share(token: 'share_6a7b'));

// From parts held apart, a key from your configuration and a token from a link.
final linked = Mountaya(
  credential: Credential(publishableKey: 'pk_live_0a1b', shareToken: 'share_6a7b'),
);

await app.close();
await visitor.close();
await linked.close();
```

A session token accompanies a publishable key, and `SessionTokenEngine` keeps one fresh: it mints
through the function you give it, mints the next 60 seconds before the token expires, or halfway
through a shorter life, never after a `401`, and runs only while something listens to its
`subscribe()` stream, which a `Mountaya` built over it does until it is closed, so a headless app
that never draws still keeps its session. `mint` is settable: the next mint calls the function you
set, and setting one mints nothing. `refresh()` mints at once, after your user signs in, and
`disable()` clears the token, its expiry and its user, so a signed-out user's credential cannot be
read off its `snapshot`. A mint that fails, a `TimeoutException` from a deadline your own call set
among the failures, is tried again 5 seconds later, each next wait twice the one before, up to those
60 seconds, as a token that arrives already spent is; but a mint you cancel, which throws the
`AbortedException` an `AbortSignal` aborted with no reason settles with, waits for `refresh()`,
`enable()` or a new listener to ask again. A session token can also be a plain value,
`.value(token)`, the `rest_schema.Session` a mint answered, `.minted(session)`, a function read on
every request, `.function(read)`, or any `SessionTokenSource` of your own, `.source(source)`, and
every kind reads `token`, the token a request sent now would carry.

`Credential(publishableKey:, sessionToken:, shareToken:)` builds the credential from parts you hold
apart, a key from your configuration and a share token from a link, and applies "a share token
replaces the key" itself, so `linked` above sends the share token alone. Parts that make no
credential, a session token with no key among them, are a `ConfigurationException`. A share link
that rides the visitor's own session takes its `Cookie` header from the `cookies:` source you give
`.share`, per request, and a write under it is refused.

Your backend mints those sessions with its secret key, through `postSession`, which the admin
unit holds: it adds `mountaya_admin` beside the client and imports it, which hangs `admin` on the
client it made.

```dart
import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

// On your backend: the secret key, which never leaves the server.
final server = Mountaya(credential: SecretCredential('sk_live_8e9f'));

// What your app's `mint` asks your backend for: a session for the user signed in to it.
Future<rest_schema.Session> mintFor(String userId) async {
  final minted = await server.admin.sessions.postSession(
    body: admin_schema.SessionCreateParams(
      publishable_key: 'pk_live_0a1b',
      user_id: userId,
    ),
  );
  return minted.data;
}

final session = await mintFor('usr_7a4e');
print(session.expires_at);
await server.close();
```

`server.admin.sessions.postSession` is a call of the client you made, held to its credential, its
retries and its error ladder as a call of the core is, and every `admin` operation hangs there
once the unit is imported: `admin.organizations`, `admin.members`, `admin.invitations`,
`admin.keys`, `admin.billing`, `admin.users`, `admin.sessions` and `admin.webhooks`. The types only
the unit's operations and the webhook events send or receive are its own library,
`package:mountaya_admin/admin_schema.dart`, imported under the prefix `admin_schema` as the core's
are under `rest_schema`: `admin_schema.SessionCreateParams` asks for a session, and the
`rest_schema.Session` it answers is the core's, which the session engine reads. An app never
imports the unit, and links none of it.

`SecretCredential('sk_live_...')` is declared on the Dart VM alone, for servers that mint session
tokens: the barrel reaches it through a conditional export that leaves it out of every Flutter
build, so an app on a phone has no symbol to call and a secret key cannot ship in one. The three
credentials are `PublishableCredential`, `SecretCredential` and `ShareCredential`, the shapes the
`Credential` factories build.

A credential or a language no request could carry is refused where the client is built, and a
credential an operation does not take is refused before its request leaves, both as a
`ConfigurationException`. A key, a token, a language, a visitor's cookie, a tag, a key for a write
and any header you pass hold printable ASCII alone; anything else is refused with a
`ConfigurationException` before a request leaves the process. The local check is the prefix, never
the length, and a credential prints each key and token by its prefix alone,
`PublishableCredential(pk_…)`, so a log never holds one.

## Writes

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
final zone = await client.studio.zones.getZone(zone_id: 'zon_8c9d');

// Renames the zone and clears its description, under the tag it was read with.
final renamed = await client.studio.zones.patchZone(
  zone_id: 'zon_8c9d',
  body: rest_schema.ZoneUpdateParams(name: 'Vallée Blanche')
    ..description = null,
  idempotencyKey: 'rename-zon_8c9d-1',
  ifMatch: zone.data.etag,
  options: const RequestOptions(timeout: Duration(seconds: 10)),
);
print('${renamed.status} ${renamed.data.name} ${renamed.etag}');
await client.close();
```

A write to an itinerary, a collection or a zone, and every operation that acts as a member, takes
a session token minted for the `studio-embedded` surface,
`surface: rest_schema.SessionSurface.studioEmbedded` on `postSession`, naming the member it acts
as, beside a publishable key carrying the `studio-embedded` scope; a token minted for any other
surface is refused there with a `401`, the `api` one a mint gives by default among them. The
organization must hold Embedded Studio, or the mint itself is refused with a `402`, and a key
without the scope has it refused with a `403`.

A body takes its required fields as required named parameters and its optional ones as optional
named parameters whose `null` is left out. A property that is optional and nullable in the contract
has three states, so it is a setter on the built value, written in a cascade: left unassigned it
is not sent, assigned a value it replaces the stored one, and assigned `null` it sends `null`, which
clears it.

A write that takes an `Idempotency-Key` sends the one you pass, or draws one, and sends it on every
attempt, so a repeated write lands once. `ifMatch:` sends the tag you read the resource under, or
`'*'`, exactly as given; a stale one is a `PreconditionFailedException` carrying the resource's tag
now, never repeated, and the client never writes a tag you did not name. A `Response` carries
`data`, `metadata`, the `status`, the `headers`, and the answer's `requestId`, `location` and
`etag`. `RequestOptions` is what one call sets for itself: the `retry` policy, its `waitBudget`
among it, the `timeout` each attempt has and the `signal` that withdraws it. A value its own
`toJson` refuses, a `Url` with no scheme among them, fails the future the method answers, before any
request, and is never thrown out of the call.

## Errors

```dart
import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
try {
  await client.studio.itineraries.getItinerary(itinerary_id: 'itn_4e5f');
} on NotFoundException catch (failure) {
  print('gone ${failure.requestId}');
} on ApiException catch (failure) {
  print('${failure.name} ${failure.code} ${failure.retryAfter}');
} on ConnectionException catch (failure) {
  print(
    'the request never arrived, after every retry it was owed: ${failure.cause}',
  );
} on ConfigurationException catch (failure) {
  print(failure.message);
} on SelectionException catch (failure) {
  print(failure.path);
}

// A call you withdraw throws its signal's reason, never an error of the ladder.
final signal = AbortSignal.timeout(const Duration(seconds: 5));
try {
  await client.studio.activities.getActivities(
    options: RequestOptions(signal: signal),
  );
} on TimeoutException {
  print('withdrawn after five seconds');
}
await client.close();
```

```dart
import 'package:mountaya_client/mountaya_client.dart';

// The contract's schedule with a longer budget of waits for this client, and no retry for one call.
final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b'),
  retry: const RetryPolicy(waitBudget: Duration(seconds: 120)),
);
try {
  await client.studio.activities.getActivities(
    options: const RequestOptions(
      retry: RetryPolicy(maxRetries: 0),
      timeout: Duration(seconds: 10),
    ),
  );
} on Object catch (failure) {
  // Whether a failure is one of the family, and whether the API answered it.
  print('${isMountayaException(failure)} ${isApiException(failure)}');
}
await client.close();
```

Every error is a `MountayaException`, an `Exception` a caller is meant to handle, so each class
ends in `Exception` where the contract's ends in `Error`, and the class an answer raises is its row
of the contract's ladder, so `on` tells them apart. Catching `ApiException` catches every error the
API answered, a `DataException` answered under a `200` included. None of the classes is `sealed`,
so a `switch` over them keeps a default, since the ladder grows with the contract, and each
declares the contract's name as `name`, which `isMountayaException` and `isApiException` read, so
they hold in a build made with `--obfuscate`, and recognise a failure of your own type that
implements `NamedException`, one you rebuilt from another process's report, by the name it
declares. An error's message ends on what to do about it, where
its status names a step: the credential to check on a `401`, where a `402`'s remedies are taken,
the scope on a `403`, a stale tag on a `412`, and on a `429` the wait, a ceiling's remedies, or the
instant a spent monthly allowance renews. The exception that caused one, a `SocketException` or a
`FormatException`, rides along as its `cause`, never as the type you catch.

A `429`, and a `502`, `503` or `504` or a dropped connection where the operation is idempotent or
carries a key, are repeated on the contract's schedule before an error is raised: two attempts
after the first, waits drawn up to a ceiling that doubles from 500 ms to 30 s, or what a
`Retry-After` names, all out of one 60-second budget, and each attempt within the larger of 30
seconds and five seconds past the operation's own time, 35 seconds for a Data API call;
`RetryPolicy`, its `waitBudget` among it, and the `timeout` are the client's to change and a call's
to override.

A ceiling is the one `429` never repeated: the seats, the published itineraries or zones an
agreement allows, the webhook endpoints an organization may hold, the invitations waiting at once
or a personal space's itineraries. It is a `RateLimitException` whose `code` reads `LIMIT_REACHED`
and whose `metadata` names the ceiling with what it allows and what is held, and its `retryAfter` is
`null`, since only something freed or a changed agreement lifts it.

An error's `code`, the first entry's, and each entry's `code` are one type, `ApiErrorCode`: every
code the Map Studio API, the Tile API and the Data API declare, as constants, so one `switch` reads
a failure of any of them. It stays open, so a code a later release of the API sends is kept as
sent, and a `switch` over it keeps a default. `hasCode` asks whether any entry carries a code, the
first or another, since a refusal may name several at once:

```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
try {
  await client.studio.activities.getActivities();
} on ApiException catch (failure) {
  final advice = switch (failure.code) {
    ApiErrorCode.limitReached => 'free a place, or change the agreement',
    ApiErrorCode.unauthorized => 'check the credential',
    _ => failure.message,
  };
  print(advice);
  if (failure.hasCode(ApiErrorCode.validationFailed)) {
    print(failure.errors.map((entry) => entry.path));
  }
}
await client.close();
```

A call is withdrawn by its `AbortSignal`: `abort()`, `AbortSignal.timeout`, `AbortSignal.any` of
several, or `AbortSignal.fromFuture` of one you hold. A call aborted before it starts sends nothing,
an abort during a request or a wait between two attempts settles it at once, and it throws the
signal's own reason, an `AbortedException` where `abort()` names none, since your cancellation is
no failure of the API and is never repeated. A `Stream` the client returns, a walk or an event
stream, is withdrawn by the signal of its `options:` too, and ends with the signal's reason, or by
cancelling its subscription; however it ends, it lets your signal go, as `AbortSignal.any` lets go
of the signals it combines once it aborts.

## Lists, streams and the Data API

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);

// A listing is read a page at a time, each page requested as the rows before it are read.
await for (final itinerary in client.studio.itineraries.walkGetItineraries(
  pageSize: 50,
)) {
  print(itinerary.name);
}

// An event stream reopens, waits and resumes on the contract's schedule, and ends on `done`.
await for (final frame in client.agent.runs.getAgentRunEvents(
  run_id: 'run_0f1e',
)) {
  if (frame.event case final rest_schema.AgentMessageEvent message) {
    print(message.content);
  }
}

// An editor stream is read as its member's user, which a session token given as a value does not
// name, so that member's own arrival is not read as the stream moving on.
final editors = client.studio.collab
    .getItineraryEvents(itinerary_id: 'itn_8f14')
    .readingAsUser('usr_7a4e');
await for (final frame in editors) {
  if (frame.event case final rest_schema.CollabPresenceJoinEvent join) {
    print(join.user_id);
  }
}

// A Data API call narrows its document to the fields it selects.
final places = await client.data.geocode(
  input: data_schema.GeocodeInput(query: 'Chamonix'),
  select: {
    'places': {'name': true, 'point': true},
  },
);
print(places.places?.firstOrNull?.name);
await client.close();
```

Beside each paged listing's method stands its walk, `walk` and the operation's name,
`walkGetItineraries`: it takes the listing's typed `query:`, its filters and `sort` sent on every
request, sets each page's `limit` and `cursor` itself, stops at the last page or at the `maxPages:`
you name, and requests no further page once your subscription is cancelled. A page holds
`PageWalk.defaultPageSize` rows, 50, unless you ask for another, up to `PageWalk.maxPageSize`, 100.
`PageWalk` is the same walk over any listing you page through yourself, handed its typed query and a
function calling the page method. A stream method answers an `EventStream`, a single-subscription
`Stream` of `EventFrame`s, each carrying its decoded `event` and its `id`, opened when it is
listened to: a `break` out of an `await for` closes it, and pausing a subscription pauses the
socket. Only a collaboration stream takes `readingAsUser`, before you listen, so naming a user on
any other stream does not compile, and the user a minted session or a session source names wins over
the one it states.

A Data API method takes `input:`, then `select:`, a `FieldSelection` written as the contract writes
one, `true` selecting a field whole. A field outside the operation's tree throws a
`SelectionException` before any request, and the narrowed document is sent in the tree's order
whatever order you wrote, so two selections of the same fields send the same bytes. Dart computes
no type from a selection, so the result type comes back whole, every field of it nullable, and a
field you did not select is `null`.

An operation this build prints no method for, one a later contract adds, is called by what it
declares: `client.send` takes the `OperationDeclaration` you write from the contract, its surface,
method, path, idempotence, budget and credential facts, whether it `declaresIdempotencyKey` and
whether it `isConditional`, each fact you leave out the one no operation states by default, and the
decoders for its `data` and `metadata`; `client.events` opens a stream by its declaration, each
frame carrying an `EventRecord`, with the client's headers alone, as a printed stream's open
carries them; `client.walk` reads a listing, with headers of your own on every page as `send`
takes them; and `client.query` calls a Data API operation by its `DataOperation`, which carries
the operation's field tree as `selection`, the tree a `select:` is checked against, with the decoder
of its result. A call made this way is held to every rule a printed method is, and
infers nothing its declaration does not state.

## Receiving webhooks

Mountaya delivers each change an organization's webhook endpoints subscribe to as a signed `POST` to
the endpoint's URL. Receiving one is the admin unit's: a server adds `mountaya_admin` and imports
it, and `constructWebhookEvent` verifies the delivery's `Mountaya-Signature` with the endpoint's
signing secret and returns the event, a class of `WebhookEvent` for each type, so a `switch` reads
what each type carries. Here on a server built on `dart:io`'s own `HttpServer`:

```dart
import 'dart:io';
import 'dart:typed_data';

import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';

// The endpoint's signing secret, `whsk_` included, kept on the server.
final secret = Platform.environment['MOUNTAYA_WEBHOOK_SECRET'] ?? '';
final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
await for (final request in server) {
  // The body exactly as it arrived, before any JSON parser reads it.
  final body = await request.fold(
    BytesBuilder(),
    (bytes, chunk) => bytes..add(chunk),
  );
  final WebhookEvent event;
  try {
    event = constructWebhookEvent(
      body.takeBytes(),
      request.headers.value('Mountaya-Signature'),
      secret,
    );
  } on WebhookSignatureException catch (refusal) {
    print(refusal.reason);
    request.response.statusCode = HttpStatus.badRequest;
    await request.response.close();
    continue;
  }

  // Each event arrives at least once: act on its `id` once.
  print('${event.id} ${event.type} ${event.created_at}');
  switch (event) {
    case OrganizationMemberUpdatedEvent(:final data):
      // The membership as it is now, and the role it held before the change.
      print('${data.object.role} ${data.previous_attributes?.role}');
    case CollectionDeletedEvent(:final data):
      print('collection ${data.object.id} deleted');
  }
  request.response.statusCode = HttpStatus.noContent;
  await request.response.close();
}
```

`constructWebhookEvent` is declared on the Dart VM alone, behind the admin unit's own conditional
export, as `SecretCredential` is behind the client's: a Flutter build has no symbol to call, so the
endpoint's secret never ships in an app. Pass the body exactly as it
arrived, a `Uint8List`, before any JSON parser reads it: the signature covers those bytes, and a
body decoded and encoded again is other bytes, which do not verify. A body read as a `String` is
verified by its UTF-8 bytes, which are the bytes Mountaya signed. The secret is the endpoint's,
`whsk_` included, answered once by `admin.webhooks.postOrganizationWebhookEndpoint`: keep it on the
server.

A delivery is refused with the unit's `WebhookSignatureException`, whose `reason` says why:
`WebhookSignatureReason.missingHeader`, `malformedHeader`, `signature` where no `v1` of the header
matches, and `timestamp` where the signature verifies and was made further from your clock than the
tolerance, 300 seconds either way unless you pass `tolerance:`. Answer it with a `400`. It is a
`MountayaException`, a row of the client's ladder that the unit's barrel publishes, so `on
MountayaException` catches it beside every other failure. While a
rotated secret overlaps its successor the header carries a `v1` for each, and either secret
verifies. `now:` states the time a delivery is judged by, which a test pins; left out, it is
`package:clock`'s `clock`. A secret that does not open with `whsk_` and a negative tolerance are a
`ConfigurationException` before the header is read. An event this build cannot type still arrives,
as `UnknownWebhookEvent` (below), so a receiver that reads a delivery its own way reads its
envelope there.

Every member of the envelope, `id`, `created_at`, `task`, `actor` and the rest, is read off the
event whatever its class. Its `data`, a `WebhookEventPayloadData`, holds the `object` its type names
and, as `previous_attributes`, the contract's name, the fields its change moved, each `null` where
it did not move and `moved` naming those that did, so a field that was `null` before reads apart
from one that stayed; a type whose change moves none types them `Never`. Mountaya delivers an event
at least once and in no set order, so keep what you act on keyed by its `id`, and answer with a
`2xx` within 10 seconds, before any slow work. An event this build cannot type, of a type a newer
contract added or whose payload its types do not read, arrives as `UnknownWebhookEvent`, holding the
contract's envelope as `admin.webhooks.getOrganizationWebhookEvents` lists it, and `WebhookEvent` is
not `sealed`, so a `switch` over it never has to name every type.

## Testing your own code

Every attempt leaves through `package:http`'s `Client`, so a test answers it with `MockClient`, or
its streaming form for an event stream, and no network:

```dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';

// A test answers every attempt itself.
final answered = MockClient(
  (request) async => http.Response(
    jsonEncode({'data': <Object?>[]}),
    200,
    headers: {'content-type': 'application/json'},
  ),
);
final client = Mountaya(
  credential: .publishable(key: 'pk_test_0a1b'),
  httpClient: answered,
);
final activities = await client.studio.activities.getActivities();
print(activities.data.length);
// A header is read by its name in any letter case, `null` where the answer sent none.
print(activities.header('X-Request-Id'));
await client.close();
```

A `Response` holds the answer's headers, their names in lower case, and `header(name)` reads one in
any letter case, as a `BinaryResponse` reads a file's, its `Content-Disposition` among them.

A client you hand no HTTP client sends through one every such client of the isolate shares, an
`IOClient` over `dart:io`'s `HttpClient`, on a device and on the VM: Dart's own HTTP/1.1 over
BoringSSL, which reads neither the system's proxy nor a user's certificate authorities. It keeps a
connection two minutes after its last request, so a reroute minutes later reuses it, and it closes
once the last client sending through it is closed, so a command-line tool ends then. An app that
wants the operating system's stack hands `httpClient:`
`CupertinoClient` on iOS or `CronetClient` on Android, and every guarantee the client makes is set
on each request, so it holds under either. A platform client may keep cookies of its own, and no
cookie rides a key here: configure it to keep none, an ephemeral session for `CupertinoClient`. A
client you hand it is yours, and `close()` leaves it open. No redirect is followed, so no
credential reaches a host the contract never named.

The client reads the time through `package:clock`'s `clock`, which a zone overrides, so a test
drives retries, the session engine's schedule and a stream's silence with `fake_async`, with no
wiring and no time of its own spent. Every jitter and every key it draws comes from the
`RandomSource` you hand it as `random:`. The client records nothing, so an app watches its traffic
through `onResponse`, told of every attempt an answer came back to:

```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b'),
  onResponse: (report) => print(
    '${report.operationId} ${report.status} attempt ${report.attempt} '
    '${report.requestId} ${report.rateLimit}',
  ),
);
await client.close();
```

The hook is told the operation, the surface, the status, the attempt, whether the answer was
replayed for a key, the request id and the rate-limit state, and runs where what it throws is
dropped, so nothing it does changes what a call answers. A test of your own error handling builds
the failure it means to handle through its class's public constructor, `NotFoundException()`, and
the map and navigation have scripted doubles of their own, below.

## The geo layer

```dart
import 'package:mountaya_geo/mountaya_geo.dart';

// A rule is a function over the wire's own values: a position is [longitude, latitude].
final line = [
  [6.8652, 45.9237],
  [6.8752, 45.9287],
  [6.9271, 45.9682],
];
final meters = routeLengthMeters(line);

// A value is written for its reader, in their language and their units, never the device's.
const units = UnitPreferences(language: 'fr-FR');
print('${formatDistance(meters, units)} ${formatLngLat(line[0])}');

// In an app's own tests, the scripted engine is the navigation, and the test answers each request.
final navigation = ScriptedNavigationEngine<String>();
navigation.start('Refuge du Couvercle');
navigation.sent[0].answer(
  NavigationRoute(line: [line[0], line[2]], duration: 5400),
);
navigation.setPosition(line[2]);
print(navigation.state.status); // arrived
navigation.close();
```

Every rule is a function at its package's top level, named as the contract's other SDKs name it,
and answers the same numbers and words they answer for the same input: the contract's fixtures
prove each one, and the contract's registry names each, so `haversineMeters` and
`searchQueryChangeOf` are spelled alike in every SDK. A rule over an itinerary reads the wire's own
values, `profileCharacteristics` and `committedPace` the segments and waypoints `getItinerary`
answers, and `roadAccessFeatures` answers the GeoJSON features a map's source takes. A preference
in `UnitPreferences` is the wire's own vocabulary, `UnitLength.imperial`, so a misspelt one does
not compile. A rule handed a position that names no place answers rather than throws: a
distance is `NaN`, a printed position `null`. A number, a date and a time of day are written
through `package:intl` with the locale you name, never `Intl.defaultLocale`, and Geo loads the date
symbols it writes with itself. A number is grouped as CLDR groups it in that locale, so 1531 is
`1,531` in English and `1531` in Polish and Spanish. `formatDateTime` writes an instant as it reads
in the IANA zone you name, `Europe/Paris` or `Asia/Kathmandu`: its date in the locale's own style
at the `DateLength` you name, `DateLength.short` being `3/14/26` in American English, its time of
day at the `TimeLength` you name, `TimeLength.short` being `13:00` in German and `오후 1:00` in
Korean, on the locale's own clock whatever clock the device is set to, or both, joined as the
locale joins them, and the long date where you name neither. It writes the Gregorian calendar
whatever calendar the locale keeps, and a time names no zone:

```dart
final instant = DateTime.utc(2026, 3, 14);
final time = formatDateTime(
  instant,
  'de-DE',
  'America/New_York',
  timeLength: TimeLength.short,
); // 20:00, the evening before in New York
final both = formatDateTime(
  instant,
  'ko-KR',
  'Pacific/Auckland',
  dateLength: DateLength.medium,
  timeLength: TimeLength.short,
); // 2026. 3. 14. 오후 1:00
print('$time · $both');
```

The zones are the tz database's full data set from `package:timezone`, every zone and every link
for an older name, `Asia/Calcutta` or `US/Eastern`, with each zone's offsets through 2037. Geo
loads it on first use where your app loaded none and keeps yours where it did; its data, about
431 KB, is compiled only into an app that calls `formatDateTime`. Loading it costs several frames
on a phone, so an app with a UI calls `prepareFormatDateTime()` once its first frame is drawn,
which decodes it on another isolate; the elements do it for you. A name the set holds no zone of
answers `null`. Every value Geo derives
compares structurally, `NaN` the same as `NaN` and `0` another than `-0`, so a rule that reports
only a change reports a real one, and a value compares equal to itself without reading what it
holds.

An engine has one shape, `Engine`: its `state`, read synchronously, `subscribe()`, a broadcast
`Stream` told every change in order, and `close()`, called by whoever made it. A broadcast stream
hands a late listener nothing, so a reader takes `state` first: in Flutter, `asValueListenable()`
does both for a `ValueListenableBuilder` or a painter's `repaint:`, and a `StreamBuilder` is given
`initialData: engine.state`. Make either once, where you make the engine, and never inside `build`,
where a new one each frame listens again.

The elements' words, colours and glyphs are the contract's own tables, printed into Geo: the words
in English and French as `WordBundle.elements`, which `resolveBundle` folds your own words over in
a `Language`, REST's, which `labelLanguage` reads off a tag such as `fr-CH`; the
light and dark colours as `ElementTokens.standard`, which you restyle with `copyWith`; and the marker
and control glyphs as `GlyphSet.marker` and `GlyphSet.control`, whose markup `parseGlyph` reads into
shapes, each painted as `glyphPaint` answers. A glyph set of your own, a licensed one, is built with
`GlyphSet.of` and drawn alone or chained over a bundled set of the same paint, box and width with
`GlyphSet.chaining`; a set that cannot be drawn is refused, as `null`, where you build it.

```dart
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

final words = resolveBundle(
  WordBundle.elements,
  language: rest_schema.Language.fr,
  overrides: WordOverrides.bySection({
    'controls': {'close': 'Fermer la carte'},
  }),
);
final tokens = ElementTokens.standard.copyWith(
  accent: const ThemeToken(light: HexColor(hex: '#e9501e')),
);
// A glyph's markup, read into the shapes a view draws, each painted as its set paints it.
final pin = parseGlyph(GlyphSet.marker.markup['map-pin'] ?? '');
final paints = [for (final shape in pin) glyphPaint(shape, GlyphSet.marker)];
// A licensed set of your own, its missing glyphs drawn from the bundled marker set.
final licensed = GlyphSet.of(
  'licensed',
  GlyphSetPaint.stroke,
  markup: {'refuge': '<path d="M3 21h18"/>'},
);
final markers = switch (licensed) {
  final set? => GlyphSet.chaining([set, GlyphSet.marker]) ?? GlyphSet.marker,
  null => GlyphSet.marker,
};
print(
  '${words['controls']} ${tokens.accent.light.hex} '
  '${paints.length} shapes, ${markers.markup.length} glyphs',
);
```

The paint a map draws its content in is a value too, restyled on a copy, and a point of interest's
glyph and colour are read off its category:

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

// Every member you leave is the contract's; a band of your own sits between two of the map's.
final paint = MapPaint.standard.copyWith(
  itinerary: MapPaint.standard.itinerary.copyWith(casingColor: '#1b1b1b'),
  layerRanks: {
    ...MapPaint.standard.layerRanks,
    'acme_avalanche': LayerRank.poi.rank + 2,
  },
);
final hut = poiStyleOf(data_schema.POICategory.hut);
print('${paint.itinerary.lineWidthStops} ${hut?.glyph} ${hut?.color.hex}');
```

An element handed an itinerary's id reads it through `ItineraryResourceEngine`, which shows its
geometry, its figures, its legs and its places at once. Answers are kept by an
`ItineraryResourceCache` you make once per client, over the function that reads an itinerary
through it, and hand to every engine, so two elements over one itinerary read it once:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

final client = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
// One cache per client: every element reading through it shares its reads.
final itineraries = ItineraryResourceCache(
  (id, surface) async => (await client.studio.itineraries.getItinerary(
    itinerary_id: id,
    query: rest_schema.GetItineraryQuery(surface: surface),
  )).data,
);
// An element handed an id shows every projection at once, once its answer lands.
final profile = ItineraryResourceEngine(itineraries, itineraryId: 'itn_4e5f');
final resource = await profile.subscribe().firstWhere(
  (state) => state is ItineraryResourceResolved,
);
if (resource case ItineraryResourceResolved(:final itinerary)) {
  print([for (final leg in itinerary.legs) leg.name]);
  print([for (final place in itinerary.waypoints) place.name]);
}
// Once your app has saved the itinerary, every element over it reads it again.
itineraries.invalidate('itn_4e5f');
// An engine you made is yours to close, as a State closes it in dispose.
profile.close();
await client.close();
```

The cache keeps the sixteen answers read last, joins a question already asked rather than asking
again, and drops a failure at once, so the next question asks again. It holds the engines watching
it weakly, so an engine you let go of without closing it is not kept alive by the cache; close the
ones you make all the same, as a `State` does in `dispose`.

## Navigation

`mountaya_navigation_flutter` follows a route on an Android or iOS phone or tablet. Its engine,
`DeviceNavigationEngine`, takes your route source, where positions come from and what says each
maneuver:

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
final location = DeviceLocationSource();
final voice = SpeechNavigationVoice(
  language: 'fr-FR',
  // Your words for each instruction, which is a copy key and its arguments. An instruction you
  // answer null for is not said.
  words: (instruction) => switch (instruction.key) {
    NavigationInstructionKey.turnLeft =>
      'Tournez à gauche sur ${instruction.name}',
    NavigationInstructionKey.turnLeftPlain => 'Tournez à gauche',
    // A waypoint a saved itinerary passes before its end, by its name.
    NavigationInstructionKey.waypoint => 'Étape : ${instruction.name}',
    NavigationInstructionKey.waypointPlain => 'Étape atteinte',
    NavigationInstructionKey.goal ||
    NavigationInstructionKey.goalPlain => 'Vous êtes arrivé',
    _ => null,
  },
);
final navigation = DeviceNavigationEngine<List<List<double>>>(
  // Your route source: one Data API request, its steps read into one vocabulary.
  route: (waypoints, signal) async {
    final found = await mountaya.data.directions(
      input: data_schema.DirectionsInput(
        activity: data_schema.ActivitySlug.hikingAndTrail,
        waypoints: waypoints,
      ),
      options: RequestOptions(signal: signal),
    );
    if (found.routes?.firstOrNull case data_schema.DirectionsRoute(
      geometry: GeoJsonLineString(:final coordinates),
      :final steps,
      :final duration,
    )) {
      final read = readDirectionsSteps(
        steps,
        coordinateCount: coordinates.length,
      );
      return NavigationRoute(
        line: coordinates,
        steps: read.steps,
        duration: duration,
      );
    }
    throw Exception('No route joins these waypoints.');
  },
  location: location,
  voice: voice,
);
navigation.start([
  [6.8652, 45.9237],
  [6.9271, 45.9682],
]);
```

`DeviceNavigationEngine` is a `NavigationEngine`, and Geo's machine, `RouteFollowingEngine`, with
the device beside it, so it reports exactly what `ScriptedNavigationEngine` reports in your tests:
the same status, progress and arrival, a traveller off the route past 50 m, and a new route asked
for by `reroute` alone, never retried. One route request is in flight at a time, handed an
`AbortSignal` that a stop or a close aborts, so your request ends with it. Each maneuver is
announced from the step that leads to it, 50 m before that step's end or as a shorter step begins,
and is said once per route, only while the traveller is on it, through the voice you give it, by
Geo's own plan, `guidancePlanOf` and `duePrompt`, which an engine of yours can say by too. Two
maneuvers on one vertex are both said, the second at the vertex; of three or more, the first and
the last; and a route whose first steps have no length says no departure, and the last maneuver of
its first vertex as the walk begins. An instruction is a key and its arguments, never a sentence:
`NavigationInstructionKey` is a Dart `enum`, so a `switch` that names every key, with no wildcard,
is told by the analyzer of each key a later contract adds. In Flutter,
`navigation.asValueListenable()` reads its state for a `ValueListenableBuilder`.

A saved itinerary is followed as one route: `readItineraryRoute` joins its segments, in their chain
order, into the route a traveller follows over all of them, each segment by its own steps and the
lines laid end to end. A traveller arrives only where the last segment ends, so every arrival before
it is a `waypointManeuver` step, named by the itinerary's waypoint standing within 60 m of where its
segment ends: your words say it with `NavigationInstructionKey.waypoint`, its `name` the
waypoint's, or `waypointPlain` where no named waypoint stands there.

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
final navigation = DeviceNavigationEngine<String>(
  // Your route source: the saved itinerary of each id, read and joined into one route.
  route: (itineraryId, signal) async {
    final read = await mountaya.studio.itineraries.getItinerary(
      itinerary_id: itineraryId,
      options: RequestOptions(signal: signal),
    );
    final itinerary = read.data;
    return readItineraryRoute(
          itinerary.segments,
          waypoints: itinerary.waypoints,
        ) ??
        (throw Exception('The itinerary holds no line to follow.'));
  },
  location: DeviceLocationSource(),
  voice: SpeechNavigationVoice(
    language: 'fr-FR',
    words: (instruction) => switch (instruction.key) {
      NavigationInstructionKey.waypoint => 'Étape : ${instruction.name}',
      NavigationInstructionKey.waypointPlain => 'Étape atteinte',
      _ => null,
    },
  ),
);
navigation.start('4f1c2a4e-0b7d-4d5e-9a63-1e2f3a4b5c60');
```

Its seams are yours, and the engine closes none of them: the app that made each closes it.
`DeviceLocationSource` reads the device's satellite position, by default once a second on Android
and at iOS's best accuracy for navigation, while your app holds location access at full accuracy,
and never asks for it: a traveller who allowed only an approximate location is read nowhere rather
than kilometres away. It reads the permission again as the app resumes, and on
`recheckPermission()`, which you call from the result of your own request. Each failure of the
reader is told to its `onError` alone, as a `LocationException` whose `kind`, a
`LocationExceptionKind`, says which, in the words all three Mountaya SDKs share: `noProvider`, a
device with no satellite positioning; `providerDisabled`, the traveller turned the device's location
off; `permissionRevoked`, location access that went; `platformFailed`, another error the platform
reports, in `detail`; and `backgroundUndeclared` and `audioUndeclared`, below. The reader reads on
after each; a position iOS cannot fix yet, indoors, is never told, since it keeps trying. With no
`onError`, every failure is dropped, nothing thrown and nothing in the zone, and a debug build
writes each to the console once, so a missing `onError` shows while you develop; a change of
location access still shows in `subscribe()`. `DeviceLocationSource(rate: LocationRate.walking)`
reads fewer fixes for a traveller on foot and spends less of the battery: on iOS at
`kCLLocationAccuracyBest` once the device moved 5 m, and on Android from the satellite positioning
every 2 seconds once it moved 5 m. A maneuver is said 55 m before it, its 50 m trigger and 5 m of
slack, so a fix every 5 m says it on time at a walker's pace, up to 9 km/h. The default,
`LocationRate.navigation`, reads every fix a navigation reads, at any pace. `ReplayLocationSource`
walks each route followed at the speed you name, from its start, stated the moment the route lands,
on Dart's timers and the device's monotonic clock, for a demo, a recording or a test under
`fake_async`; `LocationSource.fromStream` takes the positions of a location stack your app already
runs, and tells its `onError` each position the engine refuses and each error on your stream; and
`InertLocationSource`, the default, states nothing, and you hand each position to `setPosition`.
`SpeechNavigationVoice` says your sentence for each instruction through `AVSpeechSynthesizer` or
`TextToSpeech`, in the `language` you name, which every voice names, else its `fallbackLanguage`,
else the platform's own voice, lowering other apps' audio while it speaks, tells its `onError` each
failure as a `SpeechException` whose `kind`, a `SpeechExceptionKind`, says which:
`engineUnavailable`, once, where Android's speech engine did not start, so nothing is said, which
`prepare()` learns as it completes; and `audioRefused`, for each sentence whose audio the platform
refused, which is said all the same over other apps' audio, or unheard. With no `onError`, each is
dropped, a debug build writing it to the console once. `close()` shuts the platform's speech engine
down; `InertNavigationVoice`, the default, says nothing.

Asking for location access is your app's, in its own flow and words, and the plugin declares no
permission. An app that navigates declares what it reads, in `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Your position along the route you follow.</string>
```

and in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

Background location is an opt-in, yours and its store review's.
`DeviceLocationSource(backgroundUpdates: true)` keeps reading with the screen off only where the app
declares the platform's background location mode: `location` under `UIBackgroundModes` in the
Info.plist, and on Android `ACCESS_BACKGROUND_LOCATION` or a foreground service of type `location`,
which the app runs itself. Where the app declares neither, the request is refused, since the
platform would end the app, with a `LocationException` of kind `backgroundUndeclared` handed to the
source's `onError` as it starts, and positions go on while the app is in use. On iOS a voice is
heard with the screen off only where the app declares `audio` beside `location`, since iOS refuses
the audio to an app in the background that declares no `audio` mode:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>location</string>
  <string>audio</string>
</array>
```

A source started with background updates on an iOS app that declares no `audio` hands its
`onError` a `LocationException` of kind `audioUndeclared` as it starts, after
`backgroundUndeclared` where `location` is missing too, and reads on; an app that says nothing
aloud needs no `audio` mode and may let it pass. The plugin starts no
foreground service of its own, and ships no navigation screen: draw one over its state with
`mountaya_elements_flutter`, or your own widgets.

On the Dart VM and in code that holds no device, `RouteFollowingEngine` in `mountaya_geo` is the
same navigation over the same route source, with the positions you hand it.

## The map

`mountaya_elements_flutter` shows a map. Your `State` owns its engine, `MapEngine`: it makes it,
hands it to `MapView`, and closes it in `dispose`, since Dart has no deinitializer and the view
never closes an engine it was handed:

<!-- dart:skip a State class, which no function body can declare; consumer/flutter_app/lib/main.dart owns its engine the same way -->
```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

class TrailMap extends StatefulWidget {
  const TrailMap({super.key, required this.mountaya});

  final Mountaya mountaya;

  @override
  State<TrailMap> createState() => _TrailMapState();
}

class _TrailMapState extends State<TrailMap> {
  late final MapEngine map = MapEngine(widget.mountaya);

  @override
  void initState() {
    super.initState();
    unawaited(map.setTerrain());
  }

  @override
  void dispose() {
    map.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MapView(engine: map);
}
```

The engine holds what the map shows and names no Flutter or MapLibre type, so it runs and is tested
on Flutter's host runner, and every command has its effect before it returns:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b'),
  language: 'fr',
);
final map = MapEngine(mountaya);
await map.setTerrain();
// An itinerary by id, the camera framing it once it is drawn; a later call takes its place.
await map.setItinerary(
  'itn_4e5f',
  fit: const CameraFit(padding: PixelPadding.all(48)),
);
// The zones of your credential's scope, each layer at the rank its source layer declares.
await map.setZones(shown: true);

map.addSource(
  MapSource.geoJson(id: 'trail', data: GeoJsonFeatureCollection(const [])),
);
map.addLayer(
  MapLayer(
    id: 'trail',
    type: tile_schema.TileLayerType.line,
    source: 'trail',
    rank: LayerRank.poi.rank + 2,
    paint: const {'line-color': '#e64980', 'line-width': 4},
  ),
);
// A member the patch states replaces the one held, null included; one it leaves out is kept.
map.editLayer(
  'trail',
  paint: MapPatch.of({'line-color': '#228be6', 'line-width': null}),
);
final drawn = [for (final layer in map.state.layers) layer.id];
map.close();
await mountaya.close();
```

Each call draws in a slot of its own, an itinerary, a collection, the itineraries and the zones of
your scope, or a specification you hold under a name of yours, `setSpecification(specification,
name)`, and the latest call for a slot draws: one that answers after a later call answers `false`.
A call is withdrawn by the `AbortSignal` you pass as `signal:`, and gives its slot back to the call
it superseded. A `MapEngine` refuses a client whose session token is a function, or whose credential
is a secret key, with a `ConfigurationException` where you make it, before the map makes any
request: the map hands its request hook headers as values set between requests, and a secret key
authenticates no route a map fetches. A session token as a value or the session engine is taken, and
so is a share token.

`setTerrain()` shows the first terrain of the Tile API's catalogue, or the one you name, in the
variant `setTerrainVariant` asks for, light until you ask for dark, and `setStyle` shows a style of
your own. Everything the map draws is drawn again on the base map a switch brings in, a layer you
added by hand included. The labels speak the language you give the engine, a `Language` as
`labelLanguage:` or `setLabelLanguage`, which `MapState.labelLanguage` holds, else your client's,
the one it sends as `Accept-Language`, else the language the device's reader prefers first, read as
the engine is built and again by `setLabelLanguage(null)`, and English where that is none the tiles
carry. The device's language labels the map and nothing else: the map's requests still carry your
client's `Accept-Language`, `*` where it names none.

Every request the map makes for itself, for its style, its tiles, its sprites and its glyphs, is
given your client's credential, its language and `X-Mountaya-Client` where it goes to the Tile API,
and nothing where it goes to any other host a style names, a redirect included. MapLibre's own
request hook does it, which the package's native side holds while a map shows: `MapView` creates
the map on an empty style, hands the hook its rules, then asks for the engine's style, so the first
request already carries them, and hands them over again as the session engine mints each token, as
each style is asked for and where the Tile API refuses a credential your client no longer holds, a
share link visitor's cookies that moved among them. Your own headers go in `requestRules`, each a
pattern and the headers a request whose address it finds is given, applied after the client's, so
a header you set stands over Mountaya's:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final mountaya = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
final map = MapEngine(
  mountaya,
  requestRules: [
    // Your own tiles, on your own host, with your own token.
    MapRequestRule(
      pattern: RegExp(r'^https://tiles\.example\.com/'),
      headers: const {'Authorization': 'Bearer 3f2a'},
    ),
  ],
);
```

A rule is a value the hook applies on the platform's side, since it cannot call Dart for each tile:
its pattern is read by the platform's regular expressions, so write it in the syntax Dart's, Java's
and ICU's share, and it sets headers and never rewrites an address. Those requests are MapLibre's
own: a tile asked for before a first session token lands goes out under the key alone, and MapLibre
repeats a failed tile on its own schedule. Every map you show holds the hook with its own rules,
and a request takes those of the map shown last among the maps whose rules find its address, so two
maps on two origins each send their own credential, and two maps on one origin the credential of
the one shown last; as the last map goes, MapLibre is given back what it fetched with before. Your
app sets none of `maplibre_gl`'s HTTP settings, `setHttpHeaders`, `setCustomHeaders` or its request
limits, which would take the hook off. On Android, hand an `OkHttpClient` of your own, with its
proxy, its pinning or its cache, to the plugin before the first map shows, and the map's requests
are sent through it; on iOS a network delegate you set on MapLibre is kept and handed every call
first:

```kotlin
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MountayaElementsPlugin.okHttpClient = pinnedClient
    }
}
```

On iOS, set your pinning, your cache or your timeouts on MapLibre's own
`MLNNetworkConfiguration.sharedManager.sessionConfiguration`, which the hook's session is built
with, rather than answering a session from your delegate: a redirect on a session of yours never
reaches the hook, so where your delegate answers one the map's requests are sent with no
credential, and their refusals are told as any refusal is. On both platforms a redirect never
carries a credential to another host, whatever the hook's rules hold when it arrives.

The layers catalogue lists every terrain, overlay and enrichment your credential draws, read once
and shared. A map draws one classic overlay at a time and stacks enrichments over it; your word on a
layer, or on every layer of one concept, is kept by its id before the layer is drawn and across a
base-map switch; and an itinerary's restricted stretches, striped in their kind's colour beside its
line, are shown until you hide them. A classic overlay the server stamps, a forecast, is drawn for
the instant you pin with `setInstant`, as it is drawn and again as the pin moves, across a base-map
switch too, and for the present with none pinned; an enrichment never is:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
final catalogue = await map.loadLayers();
final terrains = [for (final terrain in catalogue.terrains) terrain.slug];
await map.setOverlay('snow-depth');
await map.addEnrichment('avalanche-risk');
await map.setInstant(DateTime.utc(2026, 3, 14, 9));
map.setLayerVisibility('avalanche-risk-fills', visible: false);
for (final key in map.drawnLayerKeys()) {
  if (key == 'labels') map.setKeyVisibility(key, visible: false);
}
map.setAccessRestrictionsVisibility(visible: false);
```

A Data API result is drawn under an id of its own, asked through your client from its input,
`addIsochrones(input)`, or handed over as you already hold it, `addIsochronesResult(result)`, each
kind with both, `setPointsOfInterest` and `setPointsOfInterestResult` among them; results of one
kind accumulate until you remove or clear them, and an edit asks again with the input your patch
answers, a later edit or a removal withdrawing a query still out, where a result handed over holds
no input to ask again with and refuses one.
Three geometry slots draw over everything else: the preview of an itinerary being planned and the
emphasis of the leg a reader points at, just above the itinerary's line, and the highlight of what
the reader picked, above everything:

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
final reach = await map.addIsochrones(
  const data_schema.IsochronesInput(
    activity: data_schema.ActivitySlug.hikingAndTrail,
    locations: [
      [6.8652, 45.9237],
    ],
    range: [1800, 3600],
    rangeType: data_schema.RangeType.time,
  ),
);
// A patch answers the input to ask with, built from the one held.
await map.editIsochrones(
  reach.id,
  patch: (held) => data_schema.IsochronesInput(
    activity: held.activity,
    locations: held.locations,
    range: [900],
    rangeType: held.rangeType,
  ),
);
map.removeAnalysis(reach.id);

map.setGeometry(const GeoJsonPoint([6.8652, 45.9237]), GeometrySlot.highlight);
map.clearGeometry(GeometrySlot.highlight);
```

Markers stand above everything the map draws, and the camera can be held to a pan lock and a zoom
range, the lock holding what the screen shows rather than the camera's centre. A command handed
something a map cannot take throws a `MapException` that says what to pass instead, and leaves the
map as it was; its `kind`, a `MapExceptionKind`, says which refusal it is, `markerNotFound` or
`layerNotFound` for what is not there among them, as the native SDKs name them, and its `id` the
contract's spelling. The set is open, so a `switch` over a kind ends in a default arm:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
map.addMarker(
  const MapMarker(
    id: 'hut',
    position: [6.8652, 45.9237],
    glyph: 'hut',
    label: 'Refuge',
  ),
);
// A member left out keeps the one the marker holds, and the marker keeps its place.
map.editMarker('hut', color: '#e64980');
// [west, south, east, north]: what the map shows stays within it, and null lifts it.
map.setMaxBounds([6.7, 45.8, 7.0, 46.0]);
// A limit left out is kept, and a released one goes back to MapLibre Native's own, 0 and 25.5.
map.setZoomBounds(min: const ZoomLimit.zoom(8), max: const ZoomLimit.zoom(17));
map.setZoomBounds(max: ZoomLimit.released);
```

A waypoint is placed by an edit: each tap on the map places it, and a tap within 40 logical pixels of
an active segment, such as the itinerary's line, places it on the line:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
map.setActiveSegments([
  [
    [6.85, 45.83],
    [6.87, 45.83],
  ],
]);
map.beginWaypointEdit('w1');
// MapView places it at each tap; a map drawn some other way hands its own projection.
final projection = ScreenProjection(
  point: (position) => position,
  position: (point) => point,
);
map.placeWaypoint([6.86, 45.83], projection);
final placed = map.endWaypointEdit();
```

`MapView`'s `onTap` hands you each tap, the place and the marker it fell on, where it fell on one,
and shows that marker's label beside it; a tap while a waypoint is placed places it instead.
`onCameraChanged` hands you the camera each time it comes to rest, after the reader moved it or you
did, and never frame by frame:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
String? picked;
CameraPose? resting;
final view = MapView(
  engine: map,
  onTap: (tap) => picked = tap.marker,
  onCameraChanged: (camera) => resting = camera,
);
```

The camera moves by `jump`, `ease` and `fly`, each stating only the members it changes, frames a box
by `fitBounds`, a fit this SDK computes on the canvas the map is drawn on, facing north at the
highest zoom that fits the canvas less its padding, and steps by `zoomIn`, `zoomOut` and
`resetNorth`, which turns the pitch back to 0 too, each landing at once where the reader turned
animations off. A point query answers the features the map itself drew under a point, never its
base map's, each with the layer that drew it, and `elevationAt` asks the Data API for the ground's
elevation rather than reading the drawn terrain. What happens on the
map is told by `events()`: a tap, a long press, the features a tap lands on and those a mouse, a
trackpad or a stylus hovers over, a refusal of access and its end, a failed request, and a change of
the layers catalogue. A live map asks MapLibre for the features under a hovering pointer only while
something listens to `events()`, so a hover over a map nobody listens to costs nothing:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
// A move states the members it changes; the bearing and the pitch here are kept.
map.ease(const CameraTarget(center: [6.8652, 45.9237], zoom: 13));
const fit = CameraFit(padding: PixelPadding.all(48), maxZoom: 15);
map.fitBounds([6.8, 45.8, 6.95, 45.9], fit);
map.zoomIn();
// The itineraries drawn under a point of the view, in logical pixels.
final point = map.project([6.8652, 45.9237]);
final segments = [
  for (final feature in map.itinerariesAt(point))
    feature.properties['segment_id'],
];
final ground = await map.elevationAt([6.8652, 45.9237]);
// What a credit button lists: Mountaya's credit and each source's the map draws, the style's or,
// where the style states none, the source's TileJSON's, in no order of their own.
final credits = map.credits;
var notice = '';
final told = map.events().listen((event) {
  switch (event) {
    case MapEventFeatureTap(:final features):
      notice = [for (final feature in features) feature.layer].join(', ');
    case MapEventAccessRefused(:final status, :final url):
      notice = '$status at $url';
  }
});
await told.cancel();
```

`locate()` frames the device's position at zoom 16 at most, the box its accuracy spans, and throws a
`MapException` naming the reason where there is no fix: `denied`, `noApi` or `unavailable`. It never
asks the reader for location access, and an approximate location reads as `denied`: your app asks
in its own flow, with the same purpose string and permissions [Navigation](#navigation) shows, and
until it holds location access at full accuracy a locate is refused. `MapView` hands the engine the
device's location services, `DeviceGeolocation`, where you gave it no geolocation of your own;
`InertGeolocation` turns locating off, and `Geolocation.fromFunctions` hands in a location stack
your app already runs.

Each `MapEvent` is one of `MapEventTap`, `MapEventLongTap`, `MapEventFeatureTap`,
`MapEventFeatureHover`, `MapEventFailure`, `MapEventLayersChange`, `MapEventAccessRefused` and
`MapEventAccessRestored`. `sdk-swift` names the same eight as cases of its `MapEvent`, `.tap` to
`.accessRestored`, and `sdk-kotlin` says `Click` where these say `Tap`: `MapEvent.Click`,
`LongClick` and `FeatureClick`. On a live map, the engine tells what the
request hook hears of MapLibre's own requests: a tile, a sprite, a glyph or a style refused access
as `MapEventAccessRefused` at its address, and any other failure as `MapEventFailure`, one event for
each request, a request that reached no answer, as offline, included. A refused tile of a source the
map draws names that source, so a tile of it received ends the refusal. The hook reports what it
heard once a frame at most, so a screenful of refused tiles is one message from the platform, and
each map hears what its own sources and its style name, and what nothing names while it is the one
map shown. A base map whose style does not arrive, its request failing or thirty seconds passing,
gives the map back the one shown, and the refusal of a switch it gave back stands as that base map
loads again. Where reading your client's credential throws, a cookie source or a session source
failing, the map sends nothing to the Tile API until a read answers, and tells each request it held
back as a `MapEventFailure` whose `cause` is what the read threw. `state.isAccessRequired` reads
whether a refusal stands, so a notice you raise on it comes down by itself. `featuresAt` and the
queries beside it answer at once what the map read at the last tap or hover told, since MapLibre
answers its queries later, and `queryFeaturesAt` reads the live map at any point and answers once it
has:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
final here = await map.queryFeaturesAt([200, 140]);
final layers = {for (final feature in here) feature.layer};
```

In your tests, `ScriptedMapSurface` draws a map nowhere: it answers what a renderer would, records
each move and fit, and plays taps, long taps (`longTap`), hovers, failed requests and loaded tiles,
which the engine tells as the live renderer has it tell them. Under `flutter test`, where no
MapLibre platform is registered, `MapView` draws on it, so a widget test of your screen needs no
device:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_test_0a1b')));
final surface = ScriptedMapSurface(map, canvas: const [800, 600]);
// A fit lands where this SDK frames the box on the canvas, and the surface records it.
map.fitBounds([6.8, 45.8, 6.95, 45.9]);
final framed = surface.frames.last;
// A tap plays as the live renderer tells one: a point of the canvas, and the place under it.
final tapped = map.events().firstWhere((event) => event is MapEventTap);
surface.tap([400, 300], [6.875, 45.85]);
final event = await tapped;
map.close();
```

`MapView`'s `onReady` hands you `maplibre_gl`'s own `MapLibreMapController` once the engine's first
style is drawn, for anything the view does not wrap; an app that reaches it declares `maplibre_gl`
too, within the range `mountaya_elements_flutter` names. Its credit button opens a sheet of what the
map credits, the style's credits and, for a source the style credits no one for, its TileJSON's,
each credit linking to its web address in the reader's browser, and the label of a
marker tapped stands past its pin toward the end the text runs to, to its left in a right-to-left
layout, inside the safe area and clear of the watermark's frame (below).

A map draws the pins its style names, an itinerary's waypoints and a map's points of interest, and
its markers' pins from the engine's glyph set: the bundled marker set, or the one you hand it,
`MapEngine(mountaya, glyphs: markers)`. A marker's pin is a disc in the marker's colour, the
tokens' accent where it names none, ringed, with its glyph at its centre, or a dot where it carries
none, and a colour that is no CSS hexadecimal colour draws no disc. `Glyph` draws one glyph in
Flutter, from the control set unless you name another, 16 logical pixels across unless you name a
size, in the scope's `control-fg` token unless you pass a colour:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const zoomIn = Row(
  children: [
    Glyph(name: 'zoom-in'),
    Text('Zoom in'),
  ],
);
const hut = Glyph(
  name: 'hut',
  set: GlyphSet.marker,
  size: 24,
  color: Color(0xff1c7ed6),
  label: 'Refuge',
);
```

### Your organization, the watermark and the readout

A map reads its organization as `MapView` first draws it, `MapEngine.loadOrganization`, once per
publishable key and Map Studio API origin for every map of the process, through
`postOrganizationLookup` with the key in the body and no credential; `MapEngine.organization` holds
the answer and `MapEngine.organizationRead` where the read stands, in the five states `waiting`,
`answered`, `failed`, `timedOut` and `noKey`. A client holding no publishable key, a share token
among them, reads none: its load answers `null` and throws nothing, a closed map's included, and a
closed map whose client holds a key answers what it held, refusing as `closed` where it held
nothing. The answer decides the watermark
and nothing else: which controls stand, the units, the labels' language and the base map are what
your code states, else the SDK's own, never your organization's embed settings, so what a map shows
is read off your code and never changes from afar.

The map draws the Mountaya watermark in the top-left corner of its safe area, the visual top left in
a right-to-left layout too, once the read answers that your organization holds no white label,
fails, or waits one attempt's time budget, 35 seconds unless your client names another, with no
answer, and at once where the client holds no publishable key; a later answer of white label takes
it away. A press opens Mountaya's site in the reader's language in the device's browser. Nothing a
map takes hides it: white label is your agreement's, and it alone keeps the mark off.

The safe area is the part of the map the device leaves visible, the insets the operating system
reports, read from the view itself, so a map you draw full bleed, outside a `SafeArea`, shows the
mark below the status bar, a notch or a cutout, and a `MediaQuery` you rewrite above the map moves
nothing. The map's place in the window is read again after every frame that moves it, so a map in
a scroll view, a sheet or under a transform keeps the mark in view as it moves. Every part of the
SDK's own interface keeps to the safe area and clear of the mark's frame: a `MapControls` stack in
any corner, which moves clear of the frame by the smallest move, so one in the top-left corner
starts below it; its panels, which open beside their toggle and stand below the frame where they
would reach over it; the label of a tapped marker, drawn above the mark and never over it; the
readout; and the credits. The safe area and the frame a stack keeps to are the map's own, which
the map's view tells its engine, so a `MapControls` you lay over more than the map, a header above
it among it, still stands in the map's corner and clear of the mark where the map draws it. A stack
given no map, and a `PanelControl` you use on its own, keep clear of a frame measured from the
top-left corner of the safe area of the space you lay them in. The frame is held from the map's
first draw, while the read is waiting too, so nothing moves as the mark lands, and is released only
once the read answers that your organization holds white label. Geo's `isWatermarkKeptClear` is
that rule, the one every native Mountaya SDK publishes under the same name, and the one the SDK's
own views follow. Over the map's `MapState`, which an `EngineListenable<MapState>` hands a
`ValueListenableBuilder`, the call
`isWatermarkKeptClear(state.organizationRead, whiteLabel: state.organization?.white_label ?? false)`
answers `true` exactly while the SDK keeps its own interface clear of the frame, so a view of yours
that follows it keeps clear of the mark, and gives the corner back on a white-label map, exactly
when the SDK's do. Keep your own views clear of the frame the same way: it stands `watermarkInset`
from the safe area's top-left corner on both axes, `watermarkWidth` wide and `watermarkHeight`
tall, and `watermarkClearance` is how far below the
safe area's top it ends, the four names every native Mountaya SDK publishes it under, so a search
box laid over the top of a full-bleed map, inside a `SafeArea`, starts that far down, and a sheet
you drag up stops that far below the safe area's top, as Trail's does:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
final screen = Stack(
  children: [
    Positioned.fill(child: MapView(engine: map)),
    SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, watermarkClearance + 8, 12, 12),
        child: SearchControl(map: map),
      ),
    ),
  ],
);
```

The mark is drawn by the view over MapLibre's canvas, so a snapshot you take through the
controller `onReady` hands records the canvas alone, without the mark, and a client whose transport
you answer yourself can answer the organization read too: the contract leaves both outside what an
SDK can tell from a real answer or its own drawing, and Mountaya's terms of use govern them.

A right-click or a long press opens a readout of the point: the point of interest and the zone the
map draws there, the classic overlay's band and its moment, the terrain's altitude, slope and aspect
read off the elevation tiles at zoom 13 and above, and the coordinates with a copy action that
writes the latitude then the longitude to five places, its figures in the SDK's default units in the
reader's language, the aspect in whole degrees beside its direction, `123° · South-East`, and the
overlay's moment in the device's own time zone, following the instant the map is pinned to while the
card stands as its band stays as it was read. Its card opens with its top-left corner at the point,
flipped to the left of it or above it where it would leave the safe area, then moved clear of the
watermark's frame by the smallest move. A camera move, yours or the reader's, as it starts, or a tap
closes it, and `MapView(readout: false)` turns it off, the press still told to the engine's
`events()`:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
final organization = await map.loadOrganization();
final branded = organization?.white_label ?? false;
final view = MapView(engine: map, readout: false);
```

### Controls and panels

`MapControls` floats the map's controls in one of its corners, top right unless you name another, as
the reader sees it, left and right whatever way the text runs, so `MapCorner.topRight` is the visual
top right in a right-to-left layout too, leaving the top left to the mark. From the top it reads the
zoom pair, the layers, points-of-interest and preferences toggles as one group, your own controls,
geolocate and the compass. Each flag is a plain `bool` with a fixed default, which a flag you leave
out takes: the zoom, the compass, the layers toggle and the preferences toggle show, and the
points-of-interest toggle, geolocate and the layers panel's time show only where you turn them on,
the set a new organization's embed shows. Nothing is read from your organization. The preferences
panel starts at the SDK's default units in your scope's language where you hold none, and the
controls paint your scope's tokens. A panel opens beside its toggle and stays inside the map, laid
out against the map's size rather than the screen's. Each drives the map, and `enabled: false` shuts
them all, yours among them. The layers toggle's panel shows the pictures your `thumbnail` hands and
offers the time where you turn `offersTime` on, as a `LayersPanel` of your own does (below). A
toggle opens its panel in place of any other, so one is open at a time, yours included, and you can
hoist which one is open. An open panel is a popup: a screen reader announces it by its toggle's
name, the keyboard's focus moves into it, Escape and the platform's back close it before they reach
your screen, and the focus goes back to its toggle:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
MapPanel? open;
var units = const UnitPreferences(language: 'fr');
var exporting = false;
final screen = Stack(
  children: [
    MapView(engine: map),
    MapControls(
      map: map,
      zoom: true,
      compass: true,
      geolocate: true,
      layers: true,
      thumbnail: (choice, slug) => AssetImage('assets/layers/$slug.webp'),
      pois: true,
      preferences: true,
      openPanel: open,
      onOpenPanelChanged: (panel) => open = panel,
      unitPreferences: units,
      onUnitPreferencesChanged: (next) => units = next,
      children: [
        DownloadControl(onTap: () => exporting = true),
        const PanelControl(
          panel: MapPanel('filters'),
          label: 'Filters',
          glyph: 'preferences',
          help: 'Huts only',
          child: Text('Huts only'),
        ),
      ],
    ),
  ],
);
```

A control that should answer a press its own way is composed apart, `ZoomControl`,
`CompassControl`, `GeolocateControl` and `PanelControl`, each taking its handler in place of the
map. Zoom in is disabled at the camera's zoom ceiling and zoom out at its floor. Geolocate never
asks the reader for access: it reads the standing permission without prompting, says location is
blocked while it answers refused, and is drawn in the accent until every fix it asked for settles.
A zoom step, a reset of north and a locate move the camera at once where the reader turned
animations off. Download and directions drive nothing of the map's, so their `onTap` is required.
Every button is the touch target the platform names across, 48 density-independent pixels on
Android and 44 points on iOS, and so is every row a panel or a table draws; every button, row, chip
and link is pressed from a hardware keyboard too, Tab moving the focus onto it and Enter or Space
pressing it, a 2-pixel ring in the `focus-ring` token drawn around it while the keyboard's focus
stands there, and never for a finger's or a pointer's. A panel opens beside its toggle, toward the
inside of the screen, and never leaves the window: one taller than 420 logical pixels, or than the
window, scrolls inside that height, and one opened low on a short window rises to end at its bottom
edge. The panels draw the same models the stack's do, so you can place one where you like:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
var units = const UnitPreferences(language: 'fr');
String? upsell;
// The selection drives the map; the State that makes it closes it in dispose.
final selection = LayersSelectionEngine(map: map);
final layers = LayersPanel(
  selection: selection,
  isLocked: (slug) => slug == 'avalanche-risk',
  onLockedTap: (slug) => upsell = slug,
  thumbnail: (choice, slug) => AssetImage('assets/layers/$slug.webp'),
  // Only where your organization's overlay time control allows it.
  offersTime: true,
);
final preferences = PreferencesPanel(
  preferences: units,
  onPreferencesChanged: (next) => units = next,
  map: map,
);
final pois = PoiPanel(
  map: map,
  groups: [
    PoiPanelGroup(id: 'water', label: 'Water', keys: const ['spring', 'fountain']),
  ],
);
selection.close();
```

A layers panel lists the catalogue as `LayersSelectionEngine` holds it, which drives the map, in the
map studio's four sections: the base maps as picture cards, the enrichments as switches, the points
of interest left to their own panel, the classic overlays as picture cards one category at a time
behind a segmented control, which opens on the category of the overlay drawn and keeps the one your
reader picks, and the time where you offer it. A card shows the picture your `thumbnail` hands for
it, and its name alone where it hands none; a press on a locked entry is handed to your
`onLockedTap`. The time is a slider spanning the forecast window an hour a stop, from 71 hours back
to 144 ahead, laid out around `package:clock`'s `clock` each time the panel draws, so a clock you
set in a zone, or a test's, moves it: its ticks mark every day, two days back, now, two and five
days ahead labelled, its track fills from now to the thumb, a line above it reads the thumb's
moment in the device's time zone and its distance from now, "in 6 hours", and letting go pins that
moment on the selection, which asks the map for it, a release on now pinning none, so the map
follows the clock again. It moves an hour under each arrow key, reads as an adjustable value to
assistive technologies, and is held, saying why, where the clock reads past the instants a
`DateTime` holds. Offer the time only where your organization's overlay time control allows it:
the Tile API refuses a publishable key or a share token a stamped tile asked more than 15 minutes
from the moment it arrives, so a slider would pin instants that draw nothing.

A preferences panel hands you your set back with one preference changed, and relabels the map for
a language; a points-of-interest panel offers the concepts the map draws. Each
widget takes its own `on*` handlers and its own `strings`, which replace the scope's words by their
path, so you wire and word one widget without configuring the others. The words and the glyph sets
come from the `MountayaScope` above a widget, and the colours from its tokens, read under
the colour scheme in force, the platform's brightness unless the scope states one, so a dark scheme
draws the tokens' dark values and a token you state with no dark value stands in both. `MapView`
draws its markers in the accent of the same tokens. No widget reads a Material or Cupertino theme:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
// A scope nested in another takes every setting it does not state from it.
final french = MountayaScope(
  statement: const ElementsScopeStatement(
    language: rest_schema.Language.fr,
    locale: 'fr-CH',
  ),
  tokens: ElementTokens.standard.copyWith(
    accent: const ThemeToken(light: HexColor(hex: '#e9501e')),
  ),
  child: Stack(
    children: [
      MapView(engine: map),
      MapControls(map: map, zoom: true, compass: true),
    ],
  ),
);
```

Every rule under the widgets is Geo's, so a screen of your own reads the same words, tokens and
models:

```dart
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

// A scope nested in another takes every setting it does not state from it.
final french = scopeOf(
  ElementsScope.standard,
  const ElementsScopeStatement(
    language: rest_schema.Language.fr,
    locale: 'fr-CH',
  ),
);
final tokens = ElementTokens.standard.copyWith(
  accent: const ThemeToken(light: HexColor(hex: '#e9501e')),
);
final results = {'one': '{count} résultat', 'other': '{count} résultats'};
print(french.word('controls.zoomIn'));
print(themeTokenValue(tokens.controlBg, ThemeScheme.dark).hex);
print(countedText(results, 1234, rest_schema.Language.fr));
```

### Search

`SearchControl` is a search box over Mountaya's unified search, with its results under it. Handed
your map alone, it asks the Data API through the map's client, as the native SDKs' controls do,
builds its own engine, which starts with an empty query and confined to the map's visible area and
which it closes as it goes, and moves the camera onto a row you pick, drawing it on the map in the
accent of your tokens. A `SearchEngine` you build yourself starts unconfined instead, so hand it
`isConfined: true` where you want the box's own behaviour. `fetch` sends its rounds through a
function of yours in place of the map's client, and `wording` words its rows, the words the wire's
values read as and units standing over `units` for a row's second line. Where you want the search's
configuration your own, hand it a `SearchEngine` you make with the function that asks the Data API
through your client, and close in `dispose`:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
final map = MapEngine(mountaya);
Object? failed;
final screen = Stack(
  children: [
    MapView(engine: map),
    Positioned(
      left: 16,
      top: 16,
      child: SearchControl(
        map: map,
        units: const UnitPreferences(language: 'fr-CH'),
        onError: (error) => failed = error,
      ),
    ),
  ],
);
// An engine of your own, which your State makes and closes.
final search = SearchEngine(
  configuration: SearchConfiguration(
    fetch: (input, signal) => mountaya.data.search(
      input: input,
      options: RequestOptions(signal: signal),
    ),
    language: dataLanguageFor('fr-CH'),
  ),
  isConfined: true,
);
final yours = SearchControl(engine: search, map: map);
// The query and the scope held by your State, each told back as the reader changes it.
var query = 'refuge';
var confined = true;
final held = SearchControl(
  map: map,
  query: query,
  onQueryChanged: (typed) => query = typed,
  isConfined: confined,
  onIsConfinedChanged: (scoped) => confined = scoped,
);
```

`query` and `isConfined` are controlled pairs, each with its `on…Changed`: a value you hand is told
to the engine as the box mounts and each time you change it, and a reader's edit or toggle is told
to you and to the engine at once. Left out, the box shows the engine's own query and scope.

A round is asked once the typing pauses, 150 ms, `SearchPause.standard`, or the `pause` you give
the engine, a `SearchPause` built with `SearchPause.of(duration)`, which answers `null` for a pause
below zero, so an engine is never built with one, one request per branch: itineraries, places, ways,
points of interest, zones and collections, their sections in that order whatever order they answer
in, or the branches you list in yours. A new query abandons the round in flight, whose answers land
nowhere, and a failed branch shows a line of its own while the others answer, the elements' own
words, `search.error` beside `search.retry`, never the message the API wrote, which stays on the
error your `onError` is handed. A round
confined to the visible area that finds nothing asks once more everywhere, and says so; while the
list is open, the camera coming to rest asks the round again. A pick frames a result's extent, else
flies to its point, and the map's search highlight marks it: a place as a pin, a point of interest
as its category's own, a way as its line, its extent or a pin, and moves the camera at once where
the reader turned animations off. The control takes the highlight down as it leaves, and
`onSelected` takes a pick over for an app that routes it its own way. `onError` is handed each
failed request once, `units` states a row's figures in your reader's units, the box shows a query
you set through the engine's `setQuery`, and `enabled: false` takes no typing and no press. The list
stays open while the focus stands in the control, so a hardware keyboard walks from the box to the
chips and the rows. The engine and every rule under the control are Geo's, so a list of your own
reads the same search:

```dart
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(
  credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
);
// The engine waits for the typing to pause, asks one request per branch and keeps the latest.
final search = SearchEngine(
  configuration: SearchConfiguration(
    fetch: (input, signal) => mountaya.data.search(
      input: input,
      options: RequestOptions(signal: signal),
    ),
    language: dataLanguageFor('fr-CH'),
    targets: [data_schema.SearchTarget.pois, data_schema.SearchTarget.places],
  ),
);
search.setQuery('refuge');
final settled = await search.subscribe().firstWhere((state) => state.isSettled);
search.close();
// What a list shows under a filter, and what picking a row does to a map.
for (final row in searchListState(settled, SearchFilter.places).rows) {
  final marked = pickTarget(row.payload).mark == null ? 'unmarked' : 'marked';
  print('${row.title}: $marked');
}
await mountaya.close();
```

A list of your own marks the row a reader picks with the map's `setSearchHighlight`, as the control
does, and takes the mark down with `setSearchHighlight(null)` as it leaves. Hand it the accent your
tokens read under the scheme in force, as below: a mark handed no `accent` is drawn in the standard
tokens' light accent, whatever your tokens and a dark scheme say.

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
// The rows your list shows, `searchListState(…).rows` above.
final rows = <SearchRow>[];
final list = Builder(
  builder: (context) => Column(
    children: [
      for (final row in rows)
        GestureDetector(
          onTap: () => map.setSearchHighlight(
            pickTarget(row.payload).mark,
            accent: themeTokenValue(
              MountayaScope.tokensOf(context).accent,
              MountayaScope.schemeOf(context),
            ),
          ),
          child: Text(row.title),
        ),
    ],
  ),
);
```

### Elevation profile and tables

`ItineraryProfile` is an itinerary's elevation profile: the stat strip over it, the curve with its
places pinned on it and their services above them, and, as you ask, the elevation and distance
scales, a band strip, a chip per leg, the card at the cursor and a navigator over the window shown.
It reads the itinerary by its id through the `ItineraryResourceCache` you make once per client, one
read for every element over the itinerary, and a scrub over it pins a marker on your map at the
sample and lights the leg under it, the later leg at the metre two share:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
final map = MapEngine(mountaya);
final itineraries = ItineraryResourceCache(
  (id, surface) async => (await mountaya.studio.itineraries.getItinerary(
    itinerary_id: id,
    query: rest_schema.GetItineraryQuery(surface: surface),
  )).data,
);
final screen = Column(
  children: [
    SizedBox(height: 320, child: MapView(engine: map)),
    SizedBox(
      height: 220,
      child: ItineraryProfile(
        cache: itineraries,
        itineraryId: 'itn_4e5f',
        map: map,
        parts: const {
          ProfilePart.amenities,
          ProfilePart.tooltip,
          ProfilePart.distanceAxis,
          ProfilePart.navigator,
        },
      ),
    ),
  ],
);
```

Your cache reads through your client, so the elements never call the network themselves. Each
element reads its itinerary one of two ways, each a constructor of its own: the one above reads
`itineraryId` through your `cache` with an engine of its own, which it closes as it goes, and
`ItineraryProfile.engine(engine:)`, like `ItinerarySegmentTable.engine` and
`ItineraryWaypointTable.engine`, renders an `ItineraryResourceEngine` you made and close yourself,
so an element handed neither or both does not compile. A leg's
chip is pressed only where you hand `onSegmentTap`, which is handed the leg's id, `group:<id>` for a
group shown as one leg, and writes nothing to your map; a profile built with `enabled: false`
presses nothing. The chart is painted in layers: the curve is kept for its series and repainted only as it changes, and the
cursor repaints over it on the scrub alone, which moves the map's marker at most once a frame and
never sends the itinerary's geometry again. `ItinerarySegmentTable` states the legs as a roadbook, a
row per leg with the itinerary's sparkline, its length, its climb and loss over the running totals,
and, as you ask, its altitude band, its duration and its difficulty. `ItineraryWaypointTable` states
the places, a row per pass, with a chip per service over the rows that keeps the places offering
every service picked. A row pointed at pins the marker at the leg's end, or at the place, and a
segment row lights its leg:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final mountaya = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
final map = MapEngine(mountaya);
final itineraries = ItineraryResourceCache(
  (id, surface) async => (await mountaya.studio.itineraries.getItinerary(
    itinerary_id: id,
    query: rest_schema.GetItineraryQuery(surface: surface),
  )).data,
);
// The cut-offs' writer in the time zone the device keeps, or none, so no
// cut-off is written, where the device names no zone or `formatDateTime`
// holds none of its name: it answers none for the name alone, whatever the
// moment, so the one moment tried tells them all.
String Function(DateTime cutoff)? cutoffWriter(String? zone) {
  if (zone == null) return null;
  String? written(DateTime cutoff) => formatDateTime(
    cutoff,
    'en',
    zone,
    dateLength: .medium,
    timeLength: .short,
  );
  if (written(DateTime.utc(1970)) == null) return null;
  return (cutoff) =>
      written(cutoff) ?? (throw StateError('$zone is no longer written.'));
}
final zone = await deviceTimeZone();
final roadbook = ListView(
  children: [
    ItinerarySegmentTable(
      cache: itineraries,
      itineraryId: 'itn_4e5f',
      map: map,
    ),
    ItineraryWaypointTable(
      cache: itineraries,
      itineraryId: 'itn_4e5f',
      map: map,
      formatCutoffAt: cutoffWriter(zone),
    ),
  ],
);
```

A profile and the two tables over one map never move or take down each other's marker, each
pinning under an id of its own, and each takes down what it wrote as it leaves. `onHover` hands you
the sample or the row pointed at, and `null` as it is let go, in place of the map's marker and
lit leg, as the native SDKs' elements do, for an app that shows the cursor its own way; a window
and a choice of services are yours to hoist, `window:` and `onWindowChanged`, `picked:` and
`onPickedChanged`, and `enabled: false` lets go and drives nothing. A hover or a tap draws again
the rows whose state changed and no other, and the distance scale and the chips grow with the
reader's text scale. A cut-off, and a `date` field, are written only by your `formatCutoffAt`, in
the time zone the device keeps. `deviceTimeZone()` reads it, its IANA name such as `Europe/Paris`,
over the elements package's own channel, since a Dart `DateTime` knows UTC and an offset and never a
zone's name: hand it `formatDateTime`, as the writer above does, and read it again as the app comes
back to the foreground, since a traveller crosses zones. Where it answers `null`, as it does where
no native side answers, or names a zone `formatDateTime` holds none of, hand no writer, so no
cut-off is written, never one in UTC, as ISO 8601 writes it, or in a zone of your own, as the map's
readout leaves its moment out. A test states it through `withDeviceTimeZone`.

`WaypointCard` is a card about one place: its mark and its name, the line under it, then its
services, when it can be used, how to reach it, its own fields, its links and its photos, each
section drawn only where the place states a line. A website or a booking page is a link only at a
web address, so no script is ever opened, and a tap on a link opens its address in the app the
device opens it in, the browser, the phone or the mail app, or hands it to your `onLinkTap` in place
of opening it. A photo is drawn by your `photoBuilder`, your own image loader's, and where you hand
none it is loaded from its address, only where that is a web address:

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const couvercle = [6.9271, 45.9682];
const place = ItineraryPlace(
  id: 'wpt_1',
  lngLat: couvercle,
  name: 'Refuge du Couvercle',
);
// The cut-offs' writer in the time zone the device keeps, or none, so no
// cut-off is written, where the device names no zone or `formatDateTime`
// holds none of its name: it answers none for the name alone, whatever the
// moment, so the one moment tried tells them all.
String Function(DateTime cutoff)? cutoffWriter(String? zone) {
  if (zone == null) return null;
  String? written(DateTime cutoff) => formatDateTime(
    cutoff,
    'en',
    zone,
    dateLength: .medium,
    timeLength: .short,
  );
  if (written(DateTime.utc(1970)) == null) return null;
  return (cutoff) =>
      written(cutoff) ?? (throw StateError('$zone is no longer written.'));
}
final zone = await deviceTimeZone();
String? tapped;
final card = WaypointCard(
  place: place,
  formatCutoffAt: cutoffWriter(zone),
  photoBuilder: (context, photo) => Text(photo.caption ?? photo.url),
  // A link tapped is yours to open, in place of the app the device opens it in.
  onLinkTap: (url) => tapped = url,
);
```

Every figure the elements draw is a rule of Geo's, so a screen of your own states the same rows, the
same chips and the same bands, in the reader's language and units:

```dart
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final client = Mountaya(credential: .publishable(key: 'pk_live_0a1b'));
final itinerary = await client.studio.itineraries.getItinerary(
  itinerary_id: 'itn_4e5f',
);
// The projections every data element reads, and the rows a segment table states.
final resolved = ResolvedItinerary(itinerary.data);
final series = buildElevationSeries(resolved.geometry);
const units = UnitPreferences(language: 'fr');
for (final row in itinerarySegmentRows(series, resolved.legs)) {
  final band = formatAltitudeRange(
    row.metrics.altitudeMin,
    row.metrics.altitudeMax,
    units,
  );
  print(
    '${row.name}: ${formatDistance(row.metrics.sectionDistance, units)}, $band',
  );
}
await client.close();
```

## Licence

`mountaya_client`, `mountaya_admin`, `mountaya_geo`, `mountaya_navigation_flutter`,
`mountaya_elements_flutter` and every package this repository publishes later are published under
the **Mountaya SDK License**, version 1.0, in [LICENSE.txt](LICENSE.txt), with a French translation
in [LICENCE.fr.txt](LICENCE.fr.txt). Where the two differ, the English text prevails. The licence is
source-available, not open source: you may read the code and ship it inside your own application,
in conjunction with the Mountaya services and for as long as an agreement with Mountaya is in force.
The texts are the ones the TypeScript packages ship, carried verbatim, and each package carries the
English text as `LICENSE`, the name pub.dev reads, and the French as `LICENCE.fr.txt`. The licence is
not one the Open Source Initiative approves, so pub.dev's score withholds its licence points.
`maplibre_gl` and MapLibre Native, which `mountaya_elements_flutter` draws with, are each under their
own BSD licence.

The examples under [examples](examples) are MIT licensed ([examples/LICENSE](examples/LICENSE)), so
you can copy them into your own code freely.

The glyph sets `mountaya_geo` publishes hold the markup of icons from [Lucide](https://lucide.dev),
under the ISC licence, and, for the icons Lucide derives from Feather, the MIT licence.
[THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) carries both texts, as `mountaya_geo` and
`mountaya_elements_flutter`, whose files carry the markup, each do beside their own `LICENSE`.

## Requirements

What working on this repository needs. Using the SDK needs none of it: see [Install](#install).

`mise` installs every tool the commands run, at the version `mise.toml` pins: the Flutter SDK, which
carries the `dart` every task compiles with, the Java JDK the Android builds run on, and the
Android SDK's command-line tools, whose platform, build tools, NDK and `adb` come from
`mise run android:packages`. The scripts under `scripts/` check each command-line tool they run
before they start:

| Tool | How it is installed | What needs it |
| --- | --- | --- |
| `mise` | `sh .agents/setup`, or `brew install mise` | Everything: every command runs through it |
| `flutter`, `dart`, `java` | `mise install`, at the versions `mise.toml` pins | Every task; `dart` is the one the Flutter SDK carries |
| `adb` | `mise run android:packages`, with the Android SDK's platform, build tools and NDK | The Android builds, the plugins' JVM tests and `mise run test:device` |
| Xcode, with its `xcodebuild` and `xcrun` | by hand, on macOS, at the version `mise run toolchain:check` asserts | The iOS builds, the device tests on a simulator, and `mise run ci:local`, which a release runs |
| `git`, `curl` | with the operating system | `mise run release`: the tag, its push, and the questions it asks pub.dev, Entire and the GitHub mirror; `mise run test:release`, which fakes every one of them |
| `depot` | `mise install`, at the version `mise.toml` pins, then `depot login` once | `mise run release`, which asks Depot whether CI finished green on the commit it tags |
| pub.dev login | `mise exec -- dart pub login`, once, by the person who publishes; it writes `pub-credentials.json` under `~/Library/Application Support/dart/` on macOS, `${XDG_CONFIG_HOME:-~/.config}/dart/` elsewhere | `mise run release`, which refuses where that file or its refresh token is missing, offers to log in where a terminal is attached, and never prints it |
| `lsof` | with the operating system | `mise run clean:toolchains`, which keeps what a running process holds open |

The gate reads the contract from the `../schemas` checkout beside this one, or from wherever
`MOUNTAYA_SCHEMAS_DIR` points, the Dart skill from the `../ai` checkout, or from wherever
`MOUNTAYA_AI_DIR` points, and the licence gate reads `../sdk-typescript` where it is checked out.
`mise run test:plugins:android` runs the plugins' Android unit tests with the Gradle wrapper
`flutter build apk --config-only` writes into `consumer/flutter_app/android/`, on the pinned JDK.
`mise run size:check` builds Trail in release for Android and, on macOS alone, for iOS, with the
placeholders the contract's `sdk/trail.yaml` names for its settings, and holds each package's share
of the Dart snapshot to `tool/size/<platform>.json`; Flutter writes a summary of each build under
`~/.flutter-devtools/`, which the check deletes once it passes and keeps for DevTools where it
fails. `mise run test:device` runs on every booted simulator and emulator, or on the one
`MOUNTAYA_DEVICE` names by its `flutter devices` id.

## Setup

```sh
sh .agents/setup           # Entire, the agents, the toolchain and the Android packages
sh .agents/setup --check   # what is missing, changing nothing
mise install               # the pinned toolchain alone
mise run android:packages  # the Android platform, build tools, NDK and platform tools
mise run android:emulator  # the emulator the device tests run on
flutter pub get            # the workspace's one resolution
```

## Commands

```sh
mise run ci                   # the gate: clean, the disk check, the toolchain check, the release scripts' test, the pure task, the workspace task, the plugins' JVM tests, every gate, the coverage, the publish dry runs, the builds and the size check
mise run ci:quick             # what pre-commit runs: the format check and the lints
mise run ci:coverage          # every capability with no runner and no scope sentence, and every name of the registry's `dart` column the API baselines do not declare exactly
mise run lint                 # lint:format, lint:analyze, lint:structure, lint:naming and lint:language, public_member_api_docs in every package among it
mise run gates                # the suppressions, boundaries, hot-path budgets, Trail's scenario, resolution walk, API baseline, changelog, licence, README snippets and floors, and the Dart skill's
mise run lint:hot-paths       # every hot path the contract lists for Dart, held to a live budget test asserting a count against its constant
mise run lint:trail           # Trail under examples/ held to the contract's sdk/trail.yaml: each step marked, no key's or session token's shape, the demo itinerary, the examples' licence
mise run lint:skills          # the Dart skill's snippets in ../ai, compiled in consumers under build/ that are never committed
mise run test                 # every suite on this machine: the VM's, Flutter's host runner and the plugins' JVM tests
mise run test:pure            # the pure packages on the Dart SDK alone, through consumer/pure, and Trail's session server
mise run test:workspace       # the workspace on the Flutter SDK: resolve, analyse and run every suite
mise run test:plugins:android # the plugins' Android sides' unit tests on the JVM, through consumer/flutter_app's Gradle project
mise run test:floor           # the consumers at the Dart and Flutter floors the pubspecs admit
mise run test:device          # the integration tests, then Trail's journey, on a booted simulator and emulator
mise run trail:session        # Trail's session server on 127.0.0.1:8787, minting with the keys in your shell
mise run build                # the outside-in app for Android, and for iOS on macOS
mise run size:check           # each share of Trail's release build the SDK adds, against tool/size/<platform>.json
mise run format               # format every hand-written Dart file
mise run generate             # print the generated surface, the elements' data and the plugins' channels
mise run generate:check       # fail where a printed file differs from what its source prints
mise run readme               # print the READMEs' Dart snippets into the consumers after changing one
mise run snippets -- <file.md> [...]  # compile the Dart fences of the Markdown documents you name, in consumers under build/doc_snippets/
mise run conformance          # only the contract's fixtures
mise run conformance:report   # write sdk/reports/dart.json in the contract checkout
mise run api:check            # each package's public API against its baseline under tool/api/
mise run api:update           # rewrite tool/api/<package>.txt after a deliberate API change
mise run toolchain:check      # refuse a Flutter, a JDK or an Xcode other than the pinned ones
mise run disk:check           # refuse to start the gate where the disk lacks room for it
mise run clean                # delete what this repository's builds left behind, here and nowhere else; `-- --all` every build directory, `-- --dry-run` only lists
mise run clean:toolchains     # yours to run: list the toolchains no Mountaya checkout pins, mise's installs, the Android SDK's packages and emulators; `-- --yes` deletes them
mise run test:release         # the version and release scripts against a scratch clone, bare remotes and fakes of depot, mise, pub and pub.dev
mise run version <X.Y.Z>      # write a release into the files: the pubspecs and their pins, the podspecs, the Android builds, packageVersion and the changelog
mise run ci:local             # the part of the gate CI never runs, on macOS: the Xcode check, the iOS build, the iOS size check and the device tests
mise run release <X.Y.Z>      # yours, once CI passed on the pushed version commit: the checks, ci:local, the publish dry runs, the tag and its push, pub.dev in order, the mirror
mise run release <X.Y.Z> --check  # every check, and what a release would do; nothing run, tagged, pushed or published
mise run release <X.Y.Z> --credentials  # the pub.dev login alone, offering mise exec -- dart pub login where a terminal is attached
mise run release <X.Y.Z> --devices  # start an iOS simulator and the Android emulator ci:local runs on, where none runs, and nothing else
```

The switches a run reads:

| Variable | Does |
| --- | --- |
| `MOUNTAYA_SCHEMAS_DIR` | where the contract is read from, `../schemas` by default |
| `MOUNTAYA_AI_DIR` | where `lint:skills` reads the Dart skill from, `../ai` by default |
| `MOUNTAYA_CONFORMANCE_ONLY` | runs the conformance runners of the ids it names, comma-separated |
| `MOUNTAYA_CONFORMANCE_REPORT=check` | compares a run with the report already written rather than writing one |
| `MOUNTAYA_GOLDEN=write` | rewrites the printer's golden files after a deliberate change |
| `MOUNTAYA_API_BASELINE=write` | rewrites the public API baseline, which `api:update` sets |
| `MOUNTAYA_README=write` | rewrites the README's extracted snippets |
| `MOUNTAYA_SIZE_BASELINE=write` | records the size gate's baselines under `tool/size/` after a deliberate change, or for a new Flutter pin or scenario |
| `MOUNTAYA_MIN_FREE_GB` | the free space `disk:check` asks for instead of its own figure |
| `MOUNTAYA_DEVICE` | the one simulator or emulator `test:device` runs on, by its `flutter devices` id, leaving every other booted one alone |

A release is three steps: `mise run version <X.Y.Z>` writes the version into the files; you commit
them as "version: Release v<X.Y.Z>" and push `main`, which runs CI; then, once CI finished green on
that commit, `mise run release <X.Y.Z>` runs `mise run ci:local` on it, the part of the gate CI
never runs, proves each package with `pub publish --dry-run`, tags the commit and pushes the tag
alone, publishes the five packages to pub.dev in the order their exact pins need, and waits for the
mirror. It makes no commit and pushes no `main`, and run again after a stop it resumes from what
Entire, the mirror and pub.dev hold. The workspace's release, `mise run release` in `../platform`,
runs these steps for each SDK, one at a time.

`dart run tool/workspace.dart --only <step>` runs `analyze`, `test`, `conformance` or `publish` in
each member of the workspace with the runner it needs, `dart` or `flutter`. Pre-commit runs
`mise run ci:quick`, and `.depot/workflows/ci.yml` runs `mise run ci` on Depot CI for every push,
against the `../schemas` and `../ai` commits `siblings.lock` pins; CI's runner is Linux, so it
holds the Android half, and `mise run ci:local`, which a release runs on macOS, holds the iOS half
and the device tests.

Every Dart snippet in this file and in each package's `README.md` is compiled against the real
packages by the outside-in consumers: `tool/readme_snippets.dart` prints each, a function of its
own, into `consumer/pure/lib/readme_snippets.dart` where it needs the pure packages alone, and into
`consumer/flutter_app/lib/readme_snippets.dart` where it imports Flutter, which `mise run test:pure`
and `mise run lint:analyze` analyse, and `mise run lint:readme` fails where the printed files differ
from the documents. After changing one, run `mise run readme`, and the diff is the review. A fence
that cannot compile alone opts out with `<!-- dart:skip <reason> -->` on the line above it.
`mise run lint:readme` also holds the floors table under [Install](#install) to each package's
pubspec and its plugin's Swift package, pod and Gradle build, so a floor raised there fails it until
the table says so. The Dart skill's snippets, in
`../ai/skills/mountaya-sdk-dart/`, are read the same way by `mise run lint:skills`, printed into
consumers under `build/skill_snippets/` that are never committed and analysed there, 29 of them in
three documents today; a missing `ai` checkout is a note here and a failure in CI, and
`MOUNTAYA_AI_DIR` names another. `mise run snippets -- <file.md> [...]` compiles the Dart fences of
any Markdown documents you name, the docs' pages among them, the same way: each fence, wherever it
stands in the document, a Markdoc tag around it or not, is printed into consumers under
`build/doc_snippets/` that are never committed, the pure packages' or the Flutter app's, resolved as
`consumer/pure` and `consumer/flutter_app` are, and analysed with `--fatal-infos`. A fence of
statements is printed into a function of its own; one that declares a class or a `main`, or holds
top-level declarations alone, is printed as a file of its own, under `test/` where it imports
`package:test`, `package:flutter_test` or `package:fake_async`. It names no document of its own: a
relative path is read from the directory mise was run in, and no gate runs it. It prints how many
fences it compiled and skipped, and fails naming each refused fence's document and line. The
public API of each package is printed under
`tool/api/`, which `mise run api:check` compares; after a deliberate change, `mise run api:update`
rewrites it, and a line removed or changed is a break.
