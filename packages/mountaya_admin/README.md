# mountaya_admin

Mountaya's admin unit for Dart servers: what only a server that manages an organization, mints
session tokens or receives webhooks needs. It holds every operation of the Map Studio API's
`admin` group, `postSession` among them, on the client you already made, the types only they send
and receive, and, on the Dart VM, the verification of the webhook deliveries Mountaya sends and
their reading as typed events.

It is pure Dart and depends on `mountaya_client` alone, at the same version. An app that draws a
map, edits an itinerary, queries the Data API or navigates never needs it, and links none of it. It
is one of the five packages of Mountaya's Dart SDK, published together at one version.

## Install

```sh
dart pub add mountaya_client mountaya_admin
```

## A first call

```dart
import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

// On your server: the secret key, which mints the session tokens your app's users hold.
final server = Mountaya(credential: SecretCredential('sk_live_0a1b'));

// Importing the unit hangs the `admin` group on the client.
final minted = await server.admin.sessions.postSession(
  body: const admin_schema.SessionCreateParams(
    publishable_key: 'pk_live_2c3d',
    user_id: 'usr_7a4e',
  ),
);
final rest_schema.Session session = minted.data;
print('${session.token.length} ${session.expires_at}');
await server.close();
```

`mountaya.admin.<resource>.<operationId>(…)` is a call of the client you hand it, held to its
credential, its language, its retries and budgets and its error ladder, and told to its
`onResponse` hook, as a call of the core is: `admin.organizations`, `admin.members`,
`admin.invitations`, `admin.keys`, `admin.billing`, `admin.users`, `admin.sessions` and
`admin.webhooks`. The types only the unit's operations and the webhook events send or receive are
`package:mountaya_admin/admin_schema.dart`, imported under the prefix `admin_schema` as the
client's are under `rest_schema`: the `rest_schema.Session` a mint answers is the core's, which
an app's session engine reads.

## Receiving webhooks

`constructWebhookEvent` verifies a delivery's `Mountaya-Signature` with the endpoint's signing
secret and returns the event, a class of `WebhookEvent` for each type, `UnknownWebhookEvent` for a
type this build cannot read. Pass the body exactly as it arrived, before any JSON parser reads it;
a delivery that does not verify is a `WebhookSignatureException`, whose `reason` says why, answered
with a `400`. It is a `MountayaException`, a row of the client's error ladder that this barrel
publishes and the client's leaves out, so `on MountayaException` catches it.

## Platforms

- The Dart VM, where a server or a command-line tool runs, and Flutter on Android and iOS. No web or
  desktop build is published.
- `constructWebhookEvent` is declared on the Dart VM alone: the barrel reaches it through a
  conditional export that leaves it out of every Flutter build, so an endpoint's signing secret
  never ships in an app, as `mountaya_client`'s leaves `SecretCredential` out.

The repository's `README.md`, at <https://github.com/mountaya/sdk-dart>, documents the rest:
minting sessions for an app's session engine, and a receiver from the first byte to the
acknowledgement.

## Licence

Published under the Mountaya SDK License, version 1.0, in [LICENSE](LICENSE), with a French
translation in [LICENCE.fr.txt](LICENCE.fr.txt); where the two differ, the English text prevails.
The licence is source-available, not open source: you may read the code and ship it inside your own
application, in conjunction with the Mountaya services and for as long as an agreement with
Mountaya is in force.
