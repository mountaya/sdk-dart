# `sdk-dart` specification

Mountaya's Dart SDK, for Flutter on Android and iOS: one repository, one pub workspace, five
packages, three in pure Dart and two in Flutter, on one release train.

This document is written against `sdk/SPEC.md` in `mountaya/schemas`, which is the contract.
It is not written against another SDK. `sdk-typescript`, `sdk-swift` and `sdk-kotlin` implement
the same agreement, and writing this one against any of them would make Dart a translation
rather than an implementation. Where a rule here names what another SDK does, the name is
corroboration of a rule argued on its own terms, never the reason for it. Where this document and
`schemas` disagree, `schemas` wins and this document is the defect.

The five packages are built and not yet released. The conformance report reads every capability
`pass` but the ones §11 scopes, as `sdk-swift`'s and `sdk-kotlin`'s do (§9), and the first release
ships the five together at 0.1.0 (§10).

## 1. Scope

**Contract.** This document is written against the contract as the `schemas` checkout holds it:
`VERSION` v0.10.0, `sdk/registry.yaml` at
version 21 with 263 capabilities, and `sdk/model.json` at `modelVersion` 2, which states the unit of
every operation, component and webhook event of the two OpenAPI surfaces. That is the state
`sdk-swift` and `sdk-kotlin` report against, and `siblings.lock` pins its commit once it is
pushed. The parity this SDK owes is theirs: 227 capabilities `pass` and 36 `scoped`, the 35
`studio.*` entries and `transport.browser.secret-key`, with none failing.

**Contract tag.** One tag of `mountaya/schemas`, carried by the generated `schemaVersion`
constant in `mountaya_client` and moved only by a regeneration, spelled the way Effective Dart
spells a constant. Each SDK spells it its own language's way: `SCHEMA_VERSION` in `sdk-typescript`
and `sdk-kotlin`, a top-level `const val` there, and `schemaVersion` in `sdk-swift` and here. It
lives in the client because the client is the unit generated from the model: Geo's printed files
come from the elements' tables beside the model, which carry no version of their own. Beside it the
printer writes `modelDigest`, the digest of the files the surface and the elements' data were
printed from (`sdk/SPEC.md` §11, §3 here), which names the exact model between two tags as the tag
cannot. A conformance report is keyed on the registry's own `version`, which moves with the
contract's expected values rather than with its tag, and carries the digest beside it (§9).

### The units

| Package | Layer | Is | Needs Flutter | Native code | Calls the network | Renders |
| --- | --- | --- | --- | --- | --- | --- |
| `mountaya_client` | transport, its core | credentials, the secret key among them on the Dart VM alone, the session lifecycle, retries, idempotency keys, conditional writes, the error ladder, date decoding, pagination, event streams, field selection, and the generated wire surface but the admin unit's | no | none | yes, from one type | no |
| `mountaya_admin` | transport, its admin unit | the operations of the contract's `admin` group, `postSession` among them, on `Mountaya` through an extension, the components only they reach, the webhook events and the refusal of a delivery, and on the Dart VM a webhook delivery's verification and its reading as its printed event | no | none | yes, through `mountaya_client`'s one type | no |
| `mountaya_geo` | geo | the contract's geo layer: its rules, the engines every widget renders (`ItineraryResourceEngine`, `SearchEngine`, `LayersSelectionEngine`, `GeolocateControlEngine`), the elements' words, design tokens and glyphs printed from the contract's tables, and navigation's rules and vocabulary with `NavigationEngine`, the machine every engine runs on, `RouteFollowingEngine`, and under `testing` `ScriptedNavigationEngine` | no | none | never | no |
| `mountaya_navigation_flutter` | geo, as the engine behind Geo's navigation interface | the engine a Flutter app navigates with, `DeviceNavigationEngine`, written in Dart over `RouteFollowingEngine`, the guidance that says each maneuver, and the seams it takes: where positions come from and the voice that says each maneuver | yes, for its platform channel | its own, printed by Pigeon: a location reader and the platform's speech, which read the platform and decide nothing | never | no |
| `mountaya_elements_flutter` | elements binding, and the `map` layer its engines own | the map's state and engine, `MapEngine`, with the one layer registry and the map and editing engines' rules the `map.*` capabilities prove, which name no Flutter or `maplibre_gl` type; `ScriptedMapSurface` for an app's tests; and the widgets a Flutter app shows, `MapView` over `maplibre_gl`, the map's controls and panels, the search box and the data elements | yes | its own, printed by Pigeon: the device's geolocation, its time zone, opening a link, and MapLibre's request hook (§8) | only through the app's `Mountaya` and MapLibre's own requests, never a connection of its own | yes |

The layer is the row of `sdk/SPEC.md`'s layer table the package implements, and `map` is the
layer the contract's registry names for the rendering engines' own behaviour, which an SDK whose
elements binding drives a renderer reproduces and the renderer-free geo layer cannot. **A package
is the boundary unit**: a consumer's `pubspec.yaml` names the packages it takes, and pub resolves
those and what they depend on, nothing else. A consumer of `mountaya_client` alone resolves no
Flutter, no `maplibre_gl` and no native code, whatever else this repository holds.

**The transport is two units, as the contract draws it.** `sdk/SPEC.md` ships every client as a
core and an admin unit ("The three layers, in every language"): the admin unit holds what only a
server that manages an organization, mints session tokens or receives webhooks needs, every
operation of the `admin` group, `postSession` among them, webhook receiving and the components
only those reach, and the core holds everything else, every credential included. Dart's unit is a
package, `mountaya_admin`, which depends on `mountaya_client` at exactly its version and declares
`admin` on `Mountaya` as an extension, so importing it is the whole of what a call into it asks:
`mountaya.admin.<resource>.<operationId>(…)`. The core declares no `admin` of its own and names
nothing of the unit, so an app that draws a map, edits an itinerary, queries the Data API or
navigates resolves and links the core alone. `sdk/model.json` states the unit of everything the
printer splits (§3).

**One repository, and the reason is the release train.** The five packages pin each other
exactly, and an exact pin is installable only once the package it names is published at that
version. Five repositories would mean publishing the first, waiting for pub.dev to index it,
moving the pins in the next and publishing again, with a window in between where the set is
unreleasable, and a contract change would be five commits, five reviews and five publishes. A
contributor's question is the same test: a change that touches a rule and the widget that draws it
is one diff here and a chain of them across a boundary.

**Navigation is a package of its own** so that a navigation app with no map takes no
`maplibre_gl`, and a map with no navigation links no speech engine. The elements package renders
the navigation state Geo declares and does not depend on the plugin (§2).

**Navigation needs Flutter for its channel, and for nothing else.** The contract's geo layer
imports no UI framework. `mountaya_navigation_flutter` imports `package:flutter/services.dart`,
where a platform channel lives, `package:flutter/foundation.dart` and what Pigeon prints, and never
a widget library: its engine is Dart over Geo's machine, and its native sides read the platform.
That is a consequence of where Flutter keeps its channels, not a departure from the contract, so
§11 does not list it.

### Where each unit runs

| Package | Flutter on Android | Flutter on iOS, iPadOS | Dart VM: the conformance suite, servers, command-line tools | Web, Flutter desktop |
| --- | --- | --- | --- | --- |
| `mountaya_client` | yes | yes | yes | no |
| `mountaya_admin` | yes | yes | yes | no |
| `mountaya_geo` | yes | yes | yes | no |
| `mountaya_elements_flutter` | yes | yes | no | no |
| `mountaya_navigation_flutter` | yes | yes | no | no |

**This SDK ships for Flutter on Android and on iOS and iPadOS, and for nothing else.** No web build
and no desktop build is published, and nothing here compiles, tests or supports one.

**The three pure packages also build and test on the Dart VM**, because that is where their
conformance suite runs: nothing in them names Flutter, a platform channel or `dart:ffi`, so the
suite needs no device. A Dart server or command-line tool can use them there, the secret key,
which the core declares, and a webhook delivery's verification, which the admin unit declares,
included, as `sdk-swift` keeps both on macOS and Linux and `sdk-kotlin` on the JVM. The VM is where
the rules are proven and where a server takes them; it is not a Flutter desktop target.

**The map and navigation are Android and iOS packages in any case.** `maplibre_gl` draws with
MapLibre Native there, and the native sides of both plugins are written for Android and iOS alone.

**The limits, plainly.** A Flutter web or desktop app gets nothing from this SDK, because it
publishes no web or desktop target: a pure package might compile there, and nothing here would
hold it to the contract. A web page is `sdk-typescript`'s, and reaching that SDK from Flutter
through JavaScript interop would wrap another SDK's rules, which is the bridge below.

### What each kind of app gets

| App | Takes from this SDK | Takes from elsewhere |
| --- | --- | --- |
| A Flutter app on Android and iOS | every package | nothing |
| A Flutter app that follows routes and draws no map | `mountaya_client`, `mountaya_geo`, `mountaya_navigation_flutter` | nothing, and it resolves no `maplibre_gl` |
| A Flutter app that draws a map and follows no route | `mountaya_client`, `mountaya_geo`, `mountaya_elements_flutter` | nothing, and it links no speech engine |
| A Flutter web or desktop app | nothing, since this SDK publishes no web or desktop target | no Mountaya SDK targets Flutter there |
| A Dart server or command-line tool | `mountaya_client` and `mountaya_geo`, the secret key included | nothing |
| A Dart server that manages an organization, mints session tokens or receives webhooks | `mountaya_client` and `mountaya_admin`, with `mountaya_geo` where it reads what Mountaya decides | nothing |
| A native Swift or Kotlin app | nothing | `sdk-swift` or `sdk-kotlin` |
| A web page | nothing | `sdk-typescript` |

**Server-side Dart is a real audience.** A backend computing routes, a build step drawing static
elevation charts, a webhook receiver and a command-line tool exporting itineraries take the pure
packages they use and install no UI toolkit, and §7's resolution walk is what makes that a
checkable claim. A backend that only receives webhooks or mints session tokens adds
`mountaya_admin` beside the client and nothing else.

### How a consumer reads the units

| Package | Answers |
| --- | --- |
| `mountaya_client` | How do I get Mountaya data? |
| `mountaya_admin` | How does my server manage my organization, mint its sessions and hear what changed? |
| `mountaya_geo` | What does Mountaya decide about it? |
| `mountaya_navigation_flutter` | How do I follow a route? |
| `mountaya_elements_flutter` | How do I show it? |

A consumer who asks only the first question takes only the first package, and each question they
add adds its package and nothing else.

### What a consumer declares

A normal integration declares Mountaya packages and nothing else: never `maplibre_gl`, never
Pigeon, and no location or speech plugin, whose work the packages' own native sides do. Each is an
implementation choice behind a Mountaya-owned API, and a dependency the consumer declares is one
whose next upgrade becomes their migration. The one exception is an app that reaches through
`MapView`'s ready callback to `maplibre_gl`'s own controller (§8): it declares `maplibre_gl` too,
within the range §10 states, since the analyzer asks a package to declare what it imports, and pub
resolves the one copy both of them use.

What a consumer writes beside the dependency is the platform's and stays the host's: the location
purpose strings and permissions of an app that locates, and the background mode of one that
navigates with the screen off (§8).

### No bridges

`maplibre_gl`, Dart over a platform channel to MapLibre Native's own Android and iOS SDKs, is a
dependency behind Mountaya-owned APIs, not a bridge. A bridge is a Mountaya rule written in
another language and wrapped here, and `maplibre_gl` holds none. **No package runs another SDK's
code**: the navigation engine is Dart over Geo, and the native sides of the two plugins read the
platform and decide nothing. **No `dart:ffi` anywhere**, geodesy included: a native maths library
would be faster and would make this SDK a wrapper over C. Every rule a fixture proves is compiled
from this repository's Dart.

**The line between native and Dart is drawn by one question: does the platform own it, or does
Mountaya decide it?**

| Runs natively, because the platform owns it | Runs in Dart, because Mountaya decides it |
| --- | --- |
| HTTP: `IOClient` over `dart:io`'s `HttpClient` by default, Dart's own HTTP/1.1 over BoringSSL, or the operating system's stack through the `Client` a consumer hands the client (§4) | the transport's behaviour: every `transport.*` capability |
| drawing the map: MapLibre Native through `maplibre_gl` | the map's engine: every `map.*` capability |
| a location fix, its accuracy and the standing permission | Geo's rules and engines: every `geo.*` capability, called synchronously while a widget builds and paints, and run on the VM |
| speech | the wire types, printed from the model |

**Why no rule is reached in `sdk-swift` or `sdk-kotlin` instead of written here**, each reason
enough on its own:

- A platform channel answers later, and a widget's `build` and a painter's `paint` cannot wait: a
  rule a frame reads has to be a Dart call.
- `dart:ffi` cannot reach a library on the JVM, which is where Android runs `sdk-kotlin`, and
  reaching Swift through it means a C shim over every type, which is the bridge this section
  refuses.
- The Dart VM, where servers, command-line tools and the conformance suite run, has no Swift or
  Kotlin runtime, so the pure packages would not exist there.
- `dart.json` would report the siblings' code under this SDK's name, and `PARITY.md`'s Dart
  column would be a copy of theirs.
- One Flutter app would run Swift's rules on iOS and Kotlin's on Android, so every difference
  between the two would become a difference inside one app.

### Out of scope

- **The studio.** The studio layer and its binding are TypeScript-only. They are Mountaya's
  editor, and a Flutter app does not host the editor. A rule a Flutter surface needs that the
  studio holds moves down into the geo layer of every SDK at once rather than bringing a studio
  with it, which is how it stays one rule: maneuver phrasing is the first, as
  `geo.navigation.instruction-keys`, and the moment a map's time-aware overlays show is the second,
  as `geo.layers.overlay-instant` and the time slider's rules beside it. Every `studio.*`
  capability is `scoped` here (§11).
- **A shared core.** Mountaya's rules written once in Kotlin, Rust or C and reached here through a
  multiplatform build or `dart:ffi` would make this SDK a wrapper over another language's
  implementation, and a Dart consumer's stack traces and builds would stop being Dart's. The
  fixtures are the only thing holding this SDK and the others together.
- **A web or desktop target.** A browser build would bring the contract's secret-key defences for
  browsers into scope, for consumers `sdk-typescript` already serves, and `maplibre_gl` draws no
  Flutter desktop map. The pure packages' VM build serves servers and the conformance suite, never a
  desktop app (above).
- **A transport binding.** The contract allows at most one per UI framework and asks for none. A
  `FutureBuilder` already awaits a call and a `StreamBuilder` already reads a stream, and a cache a
  consumer brings has a retry of its own that would repeat what the client already repeated, so a
  consumer who brings one turns that retry off. So no Flutter package holds a provider, an
  inherited client or a session engine's lifecycle: a widget takes what the app made as an
  argument, and nothing below the app constructs a client (§8).
- **A design system.** The elements draw with Flutter's widgets library, their own painting and the
  contract's design tokens, never Material or Cupertino, nor the `material_ui` and `cupertino_ui`
  packages Flutter moved them to, which are the app's to choose (§7).
- **Permissions and background execution.** Asking for location and keeping a session alive in the
  background are the host's decisions, with store-review consequences only the host can weigh (§8).
- **Console-only resources.** The contract does not carry them.

### What waits on the contract

Nothing a consumer observes waits on `mountaya/schemas` at registry 21: what the contract leaves
open, the fixture and runner hygiene that changes no answer, is listed for every SDK in
[`CONTRACT-GAPS.md` in `sdk-swift`](../sdk-swift/CONTRACT-GAPS.md), with this SDK's answer in each
row, and this SDK keeps no copy of it, since two copies would disagree.

## 2. The graph

```
mountaya_client ──┬──> mountaya_geo ──┬──> mountaya_navigation_flutter   (its own native sides: location, speech)
                  │                   │
                  │                   └──> mountaya_elements_flutter <── maplibre_gl (public)
                  │                                                      (its own native sides: geolocation, time zone, map hooks)
                  └──> mountaya_admin   (the admin unit: the admin group's operations, webhook receiving)
```

Arrows point from a dependency to its dependents. `mountaya_elements_flutter` also depends on
`mountaya_client` directly, since `MapEngine` takes the app's `Mountaya` (§8). Nothing else from
another SDK appears: neither plugin links `sdk-swift` or `sdk-kotlin`, and no navigation library
sits under the navigation engine.

- **`mountaya_admin` depends on `mountaya_client` alone, and nothing here depends on it.** It is
  the contract's admin unit (§1), pure Dart like the core. The core names nothing of it, and Geo
  and the two Flutter packages never depend on it, so a map or a navigation app links no admin
  surface, a claim §7's resolution walk holds rather than the graph's drawing. It reaches the
  core's transport through a package-scoped extension of the client (§7), and its printed files
  read the core's printed helpers and types where the printer put them (§3).

- **`mountaya_geo` depends on `mountaya_client` for its wire vocabulary and calls nothing.** Dart
  has no type-only dependency, so the edge is a real one, and the promise that Geo never calls the
  client is held by §7's boundary test rather than by the graph. §11 records the link.
- **`mountaya_elements_flutter` is the only package that depends on `maplibre_gl`**, and exposes it
  publicly, because the map widget's ready callback hands back `maplibre_gl`'s own controller
  (§8).
- **`mountaya_elements_flutter` owns the `map` layer.** How a patch merges onto what a map holds,
  where an edit's magnet lands, how the camera frames and steps, what a query answers, what the map
  tells, how a base map, an overlay or a geometry slot is drawn: the contract files these under
  `map` rather than `geo` because a renderer-free consumer has no map to apply them to. They are
  `MapEngine`'s, and name no Flutter or `maplibre_gl` type, so they run under Flutter's test runner
  on the host over `ScriptedMapSurface`; the renderer that applies them to a live map runs on a
  device.
- **Both Flutter packages carry native code of their own, and only that.** Each declares its
  channel's messages once and has Pigeon print the Dart, Swift and Kotlin sides (§3), so neither
  links a third-party plugin for what its native side does: the navigation plugin reads location
  and speaks, the elements plugin reads the device's geolocation and its time zone, opens a link
  in the app the device opens it in, and holds MapLibre's request hook (§8).
- **`mountaya_elements_flutter` does not depend on `mountaya_navigation_flutter`.** It renders the
  navigation state Geo declares, so a map-only app links no speech engine and a navigation app with
  no map ships no MapLibre.
- **The Flutter packages are built on Geo's and the client's public libraries**, and on the few
  names a sibling package needs and no consumer may name, which are package-scoped (§7). A file
  under another package's `lib/src/` is imported for those alone, each import carrying the
  `implementation_imports` exemption that names why, and never otherwise, which the analyzer's
  `implementation_imports` lint, raised to an error, makes an analysis failure. The headless
  promise, that a consumer can build their own widgets on Geo, is only worth making if Mountaya's
  own widgets are built the same way: what a package-scoped name does is a rule's own, such as
  Geo's value equality, or the client's credential the map signs its requests with, never a rule a
  consumer's widget would need. The client publishes what the map reads otherwise (§4).
- **The arrow never points back.** Nothing in the three pure packages depends on a Flutter one,
  and the core depends on no other Mountaya package, and §7's resolution walk is what proves it
  rather than the directory layout.
- **The repository is a pub workspace, and nothing drives it but pub and mise.** The root
  `pubspec.yaml` lists the five packages and the private tool packages under `workspace:`, each
  member declares `resolution: workspace`, and the workspace has one resolution and one committed
  `pubspec.lock`. Pub already resolves, analyses and formats the members as one. What it does not do
  is run each member's tests with the right runner, so `tool/workspace.dart`, a private package of
  the workspace, runs a command in each member, `dart test` for a pure one and `flutter test` for a
  Flutter one, reading the members from the root's `workspace:`, and the mise tasks call it. No
  second tool sits between a task and pub: a monorepo tool that versions, caches or publishes the
  members would be a tool `mise.toml` cannot pin and a resolution its own dependencies join, for
  work the release train does with one version (§10).
- **The workspace's resolution is not a consumer's.** Once one member depends on Flutter,
  resolving the workspace needs the Flutter SDK, so the workspace cannot show that a pure package
  resolves without it. The three pure packages are resolved a second time apart from it, by a
  consumer package outside the workspace that depends on them by path, with the `dart` the pinned
  Flutter SDK carries and no Flutter SDK on the path (§7, §10): that is the resolution a Dart
  backend makes.
- **One version across the repository, and every internal pin exact** (§10). Third-party
  dependencies are caret ranges.
- **A floor lives in a `pubspec.yaml` or a native build file, and the README's floors table is
  its one copy in prose.** The README's Install section states every published package's Dart,
  Flutter, iOS and Android floors in one table, since that is where a developer looks for them,
  and `mise run lint:readme` holds each cell to the file that states it, so a floor raised there
  fails the gate until the table follows; anywhere else, prose names the reason for a floor, never
  its number, since a number no gate holds is a second copy the next bump leaves behind. The gate
  reads a pubspec's `environment`, the release each constraint admits first, a plugin's Swift
  package and its pod, which must state one iOS, and its Gradle build's `minSdk`, and holds every
  published package to one row, a pure package's Flutter, iOS and Android cells a dash, since it
  states none. The pure packages' Dart floor is the oldest language version whose features their
  code uses: the extension types the open enums are (§3), the class modifiers that close the error
  ladder (§4), the dot shorthands a credential is written with (§4), and pub workspaces; the admin
  unit's is the core's, since its printed files are the same printer's. The elements package takes
  `maplibre_gl`'s Flutter floor and its Android and iOS floors. Each plugin's native floors are the
  ones its own platform calls need, and no more, so a navigation app is not held to MapLibre's.

## 3. Generated surface

**Source.** `sdk/model.json` from `mountaya/schemas` at the recorded tag: `openapi/api.yaml`,
`openapi/tiles.yaml` and `graphql/data/*.graphqls` restated as one language-neutral document,
built there and compared byte for byte by that repository's own gate. The bundles and the SDL
remain the description. The model is what a generator reads, so the questions every language
would otherwise settle on its own are settled once: which encoding says a value may be null, what
an inline schema is called, which credentials an operation declares, what a query's full
selection is and in which order. Beside it, `sdk/elements/` holds the three tables the elements
print (below).

**Generator.** A printer in this repository, a library under `tool/` with an executable beside it,
run as `mise run generate` and checked by `mise run generate:check`, which fails on drift and is
part of the gate. It writes `packages/mountaya_client/lib/src/generated/` and the three surface
libraries below, `packages/mountaya_admin/lib/src/generated/` and the admin unit's library of
types, `admin_schema.dart`, and `packages/mountaya_geo/lib/src/generated/`, from the contract checkout and,
for `packageVersion` alone, from `mountaya_client`'s pubspec (below). It prints final bytes itself, with
no formatter between it and the file, so no formatter release can move the output; it lays them
out as `dart format` would at the repository's page width so they read like the rest of the tree,
and the format check leaves the generated directories out, since `generate:check` already holds
every byte of them and a formatter upgrade would otherwise fail the gate on files no person wrote.
It refuses a `modelVersion` it was not written for and a `kind` it does not know, and never skips
one. It decides only what a language decides: the Dart type for each shape, where a file goes. It
is held by golden files a miniature model prints, one of every kind, and `MOUNTAYA_GOLDEN=write`
rewrites them after a deliberate change, so the diff is the review. One file holds one type, named
in `snake_case` after it, under its surface's directory. A printed file carries a header saying it
is generated and from what, the contract's tag and `modelDigest` among it, with an
`ignore_for_file` naming the lints a contract name trips.

**No `build_runner` and no `json_serializable`.** A second generator between the model and the
bytes would be a second program whose output moves with its own releases, and the gate could not
tell which of the two moved.

**The admin unit is printed into its own package, by the unit the model states.** `sdk/model.json`
states a `unit`, `core` or `admin`, on every REST and Tile API operation, template, component and
webhook event, and the printer splits the surface by that key and by no list of its own
(`sdk/SPEC.md`, "The three layers, in every language"). An operation, a component and a webhook
event of the admin unit, with the queries, bodies and inline types only they reach and the facts
its tests read, are printed under `packages/mountaya_admin/lib/src/generated/`, and everything
else where it was printed before. The core is printed whole before the unit, so an inline type both
reach is the core's. The printer refuses, each by name, a REST or Tile API operation, template,
component or webhook event that names no unit or one it does not know, a group whose operations
span both units, anything of the Tile API in the admin unit, webhook events of two units, and a
printed file of the core that would name a type of the admin unit: a core that compiles only beside
its admin unit is refused as it is printed, a defect in the contract's `CORE_SCHEMAS`, mended there.
A printed file of the unit names a core type as a file of the core would: through the core's
public `rest_schema.dart` under its prefix, or, inside the surface's directory, by importing the
type's own file. That file, the core's printed helpers and its seam it reads from
`package:mountaya_client/src/…`, and it names `implementation_imports` in its printed
`ignore_for_file` where it does so and nowhere else, which the printer decides from the imports the
file writes: the generated directories are outside the suppression count (§7), and the printer
writes such an import from the admin unit alone.

**The channel messages are Pigeon's.** Each plugin declares its channel once, in a Dart file under
its `pigeons/` directory, and Pigeon, pinned in the workspace, prints the Dart, Swift and Kotlin
sides of it, so the three cannot disagree about a field, where three hand-written codecs of one
message are three copies of it. Pigeon prints its platform-channel output only: its interop mode
reaches native code through FFI and JNI, which `dart:ffi`'s refusal covers (§1). `mise run
generate` prints them too, and `generate:check` holds them like the rest.

**Frozen, in every language at once:**

- `operationId` is the method name, verbatim, with no rename table, and the contract freezes it
  from 1.0.
- `x-sdk-namespace` is `<group>.<resource>`, the groups being `studio`, `admin` and `agent`. Tiles
  and Data are deliberately un-namespaced.
- An operation marked `x-sdk-ignore` is emitted by no client as a method. The model lists those
  routes under `templates`, apart from the operations, so a printer that binds a method to every
  operation cannot bind one: they are what a map renderer fetches on its own, the tiles and the
  base map's style, TileJSON, sprite and glyph documents. The printer emits each as a URL template
  the map reads (§8), never as a method a caller awaits.
- Idempotence is read from each operation's `x-idempotent`, never inferred from its method. A
  facts gate compares every fact the transport reads at request time with the model, operation by
  operation: the method, the path, the idempotence flag, the six credential facts, the attempt
  budget (`timeoutMs`), whether the operation takes an `Idempotency-Key` and an `If-Match`, its
  pagination, its success statuses with the headers each declares, its declared error statuses,
  and the count, and beside them the `tasks` a write triggers, which name the `task` its webhook
  events carry and which no request reads. A generator that dropped one would ship a client that
  repeats a write after a dropped socket, or sends a write with no key, and nothing else would
  fail.
- A generated file is never hand-edited. A wrong shape is a defect in the description.

**Nullability, under every encoding.** The bundles are OpenAPI 3.1.1 and say a value may be null
the 3.1 way, a type array carrying `'null'` or a `oneOf` with a `null` branch. The model reads
both, and 3.0's `nullable: true` beside them, and states one flag, which is the one the printer
reads. A printer reading only the 3.0 flag finds no nullable field in these bundles, and in Dart
that is a non-nullable field for a value the server legitimately sends as null, such as the
`description` of a collection that has none: the decode fails on the first real response. A
property absent from `required` is optional, and a property with a `default` stays optional,
because applying the default is the server's job and a generated one is a second copy of it.

**Namespaces, in Dart's library system.** Dart has no nested types, so a surface's namespace is a
library: `package:mountaya_client/rest_schema.dart`, `data_schema.dart` and `tile_schema.dart`, the
surfaces the TypeScript and Swift SDKs name `RestSchema`, `DataSchema` and `TileSchema`. None is
exported from the package's barrel. A consumer imports the one it names under a prefix,
`import 'package:mountaya_client/rest_schema.dart' as rest_schema;`, and writes
`rest_schema.Itinerary`. Many names exist on more than one surface, not always with one shape. The
contract's `Error` and `Errors`, components of both REST surfaces, are printed as no type: the
model marks them envelopes, which the transport reads as its own `ErrorEnvelope` and `ErrorEntry`,
so no printed `Error` shadows `dart:core`'s class. Inside the generated libraries `dart:core` is imported under a prefix too, so no
name the contract adds can shadow a core one there. The Data API's `DateTime` and `String` scalars are Dart's own types,
not generated ones. **The admin unit's types are a library of their own**,
`package:mountaya_admin/admin_schema.dart`, imported under the prefix `admin_schema` as
`rest_schema.dart` is under `rest_schema`: every REST type only the unit reaches, the components of
its operations and of the webhook events and the queries, bodies and inline types of its
operations, while `rest_schema.dart` keeps the core's. A server names
`admin_schema.SessionCreateParams` beside `rest_schema.Session`, which a mint answers and the core
keeps. `sdk-kotlin` prints the unit's types into `AdminSchema`, a namespace of their own, since
Kotlin extends no object across modules, and the other SDKs take the same word; Dart writes that
namespace as a library under its prefix. Each type is declared once, in the package of its unit.

**Names are the contract's, verbatim, but an enum member's.** Effective Dart's casing would
camel-case `activity_id`; the generated names are not adjusted, and the generated files' header
says so. A casing transform is a rename table in disguise: graphql-codegen's default turns the
contract's `POICategory` into `PoiCategory`, a name the contract never published. One concept
spelled differently per surface, kebab-case on REST and SCREAMING_SNAKE_CASE on the Data API, stays
a type per surface, and a geo rule that accepts both takes an adapter at its edge so the rule itself
speaks one vocabulary. **A contract name Dart cannot spell is a printer error**, a reserved word or
a character no identifier carries, never a silent rename; none exists at this tag. An enum member's
words are the one exception, and the contract's own (below).

**An enum member is printed under its words**, by the one rule `sdk/SPEC.md` §9 states for every
SDK and `check:surfaces` holds every name to, so the words are the contract's and not a table of
this printer's. Printed whole, a member repeated its type at every use,
`tile_schema.TileLayerType.TileLayerTypeLine`, and a Data API one shouted,
`data_schema.ActivitySlug.HIKING_AND_TRAIL`. A member's words are its `x-enum-varnames` name with
its type's name taken off the front, split before each capital, or its Data API name split at each
underscore, and Dart writes them in lowerCamelCase, as Effective Dart writes a constant:
`TileLayerType.line`, `TileSourceType.rasterDem`, `Language.fr`, `ActivitySlug.hikingAndTrail` on
either surface, `TrailDifficultyType.mtb0` for REST's `TrailDifficultyTypeMtb0` and the Data API's
`MTB_0` alike. A first word that starts with a digit keeps its type's last word in front of it,
since no identifier starts with one: `TileSourceSize.size512`, `UsageStatusClass.class2xx`,
`WebhookHealthWindow.window24h`. A word Dart reserves takes a trailing `_`, as `dart:io` spells
`HttpStatus.continue_`: `ManeuverType.continue_`, `IdempotentReplayed.true_` and
`InvoiceStatus.void_` at this tag. A set the contract writes inline is named by the model's
`enumNames` where it states them, which `x-enum-varnames` gives the eight listings' `sort`, a
leading `-` read as `Descending`, so `-updated_at` is `GetItinerariesSort.updatedAtDescending`; an
inline set the model names no member of prints its type with no constant, its values listed in its
documentation. The type keeps its name and the wire value is untouched, so every decoder reads by
value as it did. The printer refuses a name the rule reads no words off, two
members printed alike, and a member printed as a name its type answers itself, `value`,
`fromJson`, `toJson`, `values`, an import prefix the printed file reads or a member of the `String`
or `int` the type implements, naming each member it is about; none exists at this tag.

**One declared type set for the shared scalars.** The Data API's `GeoJSON`, `DateTime` and `URL`
scalars and REST's `GeoJSON*` components map onto one set of types: the GeoJSON types declared
once by hand in `mountaya_client`, since RFC 7946 rather than the bundle is their definition, then
`DateTime` and `Url`, the web address declared by hand beside them. A geometry read from REST and
one read from the Data API are one Dart type.
A geometry compares by its type and its positions, and is equal to itself, and to one sharing its
positions, before any position is read, so a map that diffs an unchanged value against itself on
every redraw reads none of them, and a geometry holding `NaN` is equal to itself, as `==` asks.

**Generated types are the vocabulary.** Geo and the Flutter packages alias a generated type, never
copy it: `typedef DirectionsResult = data_schema.DirectionsResult;`, so a consumer names it from
Geo alone. A hand-written structural twin compiles while missing a field the contract added, and
the divergence surfaces as a request the platform rejects rather than as a type error. A
hand-written type exists only where the wire's vocabulary stops, for what the SDK derives, such as
an elevation series or a navigation state, and never for what it receives.

**A printed value writes nothing it holds into text.** No printed type declares a `toString`, and a
value the wire's readers refuse is named by its JSON kind alone, never quoted, so a property the
model marks `secret`, a session's `token`, an endpoint's `secret`, a setup intent's
`client_secret` and a share link's `share_token`, is never printed by this SDK and has nothing to
redact; the printer's own test fails the day a printed type writes a value into text, naming the
marks it must then honour.

**Forward compatibility.** An app in the field outlives the tag it was built against: the server
moves to the next tag while a build on a phone does not. A decoder ignores a key it does not know,
so a property the contract adds decodes. A wire enum is an open vocabulary, an `extension type`
over the wire's own type with a `static const` member per value the contract names, each named by
its words (above), as the Dart conventions spell an open set. The wire's type is `String` for every enum but the tile-size ones,
which are integers on the wire and are extension types over `int`. A value this build has never
seen decodes as itself and a new member is additive, where a Dart `enum` fails the whole response
on the first unknown value and turns every member the contract adds into a break in a consumer's
exhaustive `switch`. An extension type is erased at run time, so `is` cannot tell one from its wire
type; a consumer compares values, and the generated documentation says so. A discriminated union
follows the same rule by other means: an abstract class each member component implements, never
`sealed`, with an `unknown` member holding the object that arrived, so a member the contract adds
decodes in a build made before it and breaks no `switch`. Dart lets a class implement two
interfaces, so a component that is a member of two unions needs no special case. A member's
discriminator is a constant the member writes itself, and a union the contract writes inline with
no discriminator is read by trying its members in the contract's order, the first that reads
winning, and holds `unknown` where none does. GeoJSON is the exception that is closed, a `sealed`
family written as one library: RFC 7946 fixes the seven geometries, and the Data API refuses any
other `type`.

**An error's code is one printed vocabulary across the surfaces.** `ApiErrorCode`, in
`lib/src/generated/api_error_code.dart` and exported from the barrel, is the union of the codes the
Map Studio API's `ErrorExtensionsCode`, the Tile API's `ErrorExtensionsCode` and the Data API's
`ErrorCode` declare, as `sdk/model.json` names them, printed by the printer's error-code step
(`tool/lib/src/printer/client/error_code_printer.dart`) from the model and never by hand, one
`static const` a code, documented with the surfaces that declare it. It is open as every wire enum
is, an extension type over `String`, so a code a later release of the API sends is kept exactly as
sent. `sdk/SPEC.md` §3 names it `ApiErrorCode` in Dart and Kotlin and `APIErrorCode` in Swift,
since the Data API's own `ErrorCode` is already a name of `data_schema.dart`, which stays the
type a Data API value declares, such as a search branch's failure.

**Coding is written by the generator.** Every generated type carries its own `fromJson` and
`toJson`, printed with it and called statically, never through `jsonEncode`'s dynamic hook. Every
object a request body reaches is closed in the contract, so a key the bundle does not declare is a
400: the keys a request writes are printed from the model and from nowhere else. A key is the
contract's name as a string, and a timestamp and a URL are read and written through their wire
forms, the anchored string and the URL's string.

**A printed value is equal to itself before any field is read.** Every printed `==` answers
`identical(this, other) || (…)`, the comparison of each field after it, as the geometries and Geo's
values compare (§8), so a value a redraw compares with itself reads none of its fields, and a value
holding `NaN` is equal to itself, as `==` asks.

**A number is read as JSON gives it.** `jsonDecode` answers `5400` with an `int` and `5400.5` with
a `double`, so a field the model types `number` is read as `(value as num).toDouble()`, and a field
it types `integer` takes a `num` with no fraction and fails the decode on one that has one. A cast
straight to `double` is the commonest way a Dart client fails on its first real response, and the
printer never writes one.

**Where a method hangs.** `Mountaya` holds a getter per group of the core, a getter per resource
beneath it, and the operations as methods: `client.studio.itineraries.postItineraryDuplicate(...)`
for `x-sdk-namespace: studio.itineraries`. The Tile API's operations hang on `tiles` and the Data
API's on `data`, named by the model's operation name (`client.data.directions(input: ...)`). The
admin unit's group hangs on the extension the unit declares, `extension ClientAdmin on Mountaya {
Admin get admin }`: `client.admin.sessions.postSession(...)` once
`package:mountaya_admin/mountaya_admin.dart` is imported, and nowhere otherwise, as the contract
spells a call into the unit in every language but TypeScript. Each accessor is a printed class
named from its segments, which a consumer reaches through the getter and rarely names. A Data API
method takes `input:`, then `select:`, then `options:`.

**A name the contract does not give is synthesized once, and never twice.** An operation's query
is the type `<OperationId>Query` and a body it takes in more than one media type is
`<OperationId>Body`, the operation's name with its first letter uppercased, in its surface's
library. A synthesized name a component, an inline type or an accessor already holds is a printer
error, never a silent rename. A body in more than one media type has a named constructor per type,
in the contract's order: `.json` for `application/json` and `.multipart` for
`multipart/form-data`, the form being a type whose properties become its parts. The model names
the one inline form the bundle writes, `PostItineraryPreviewMultipartBody`, itself. Each part is
`form-data` under its field's name; a text part carries no media type, and a file part carries the
file name and the media type the model's `encoding` states for its property, which the printer
reads from `requestBody.content[].encoding` and writes into the form's `toMultipart`, the
preview's `file` as `application/octet-stream`. The printer refuses an encoding it would print as
nothing: one naming a property the form does not hold, one for a text part, which a form writes
with no media type, one on a body that is no form, one naming a part twice, and one stating more
than its `contentType`, so an encoding the contract grows stops it rather than sending a part
wrongly. A part sent through `send` by its declaration carries the media type its caller gives, and
`application/octet-stream` where it gives none, which RFC 7578 has a sender write for a file of no
known type; inside its quotes a name holds no quote and no line break, each percent-encoded
(`transport.request.form-parts`).

**A call is written from what the operation declares.** Path parameters are `required` named
parameters, named verbatim. The query parameters are one value passed as `query:`, and the body is
one value passed as `body:`. A query parameter is a scalar or a list of scalars, a list written one
pair per item, OpenAPI's default; the printer refuses every other shape, an object, a map of
free-form keys, a value of no declared type and a list of any of them, so the first one the
contract adds stops it and is decided then, as it stops both native printers. None exists at this
tag. A value a caller builds takes its required fields as `required` named
parameters and its optional ones as optional named parameters whose `null` is left out:
`rest_schema.ItineraryCreateParams(activity_id: id, is_private: false, name: 'Tour du Mont Blanc', description: 'Seven days.')`.
An optional named parameter the contract adds changes no call site, which is the contract's own
versioning (a required field added to a request is a breaking change there), so Dart needs no
builder for it.

**The headers a call carries are the client's, never an argument.** `sdk/model.json` lists a
caller's own headers under `headerParameters`, and at this tag it lists none: `Accept-Language` is
the client's configured language, `X-Mountaya-Client` names the SDK (§4), `Last-Event-ID` is what a
stream's reopen sends, and `Idempotency-Key` and `If-Match` ride a call's own arguments. A write
whose operation declares `idempotencyKey` takes `idempotencyKey:`, the key a caller passes to make
two of its own calls one write, and otherwise draws one (§4). A write whose operation declares
`conditional` takes `ifMatch:`, the `etag` the caller read the resource under or `'*'`, sent as
given on every attempt and never written for a caller who named none (§4). Every method takes
`options:`, a `RequestOptions`, which carries what §4 lets a call set for itself: the retry policy,
its wait budget among it, the attempt budget as `timeout`, and the call's `AbortSignal`, the names
both native SDKs give them.

**Three states, and a setter records the third.** A property that is not required and is
nullable, on a schema a request sends, has three states in the contract's model: left out, a
value, and `null`. Dart has no `T??`, and a parameter cannot tell an argument of `null` from one
left out unless its default is a sentinel, which types the parameter `Object?` and moves the type
check to run time. So such a property is not a constructor parameter. It is a setter on the built
value, written in a cascade, and a setter runs on every assignment, `null` included, with the
property's own type: left unassigned it is not sent and the stored value is untouched, assigned a
value it replaces, and assigned `null` it sends `null` and clears.
`rest_schema.ItineraryUpdateParams(name: 'Tour du Mont Blanc')..description = null` renames the
itinerary and clears its description. The rule reaches every such property, a value object a
merge body embeds included (`WaypointTiming`'s `cutoff_at`, for one), and each one's documentation
says so where a caller reads it. Every other optional property is a named parameter whose `null`
is left out. A body is encoded once per call, before the first attempt, so a value assigned during
a call changes nothing that call sends. A printed method that answers a `Future` encodes inside its
own `async` body, so a value whose `toJson` refuses it, a `Url` with no scheme among them, fails the
future with `ConfigurationException` before any request and is never thrown out of the call.

**What a call returns.** A REST or Tile operation returns a `Response` carrying `data` and, where
the operation declares one, `metadata`, which is the envelope's `extensions.metadata`, and the
answer's status, its `X-Request-Id` as `requestId`, and its headers, their names in lower case,
which `header(name)` reads in any letter case, as both native SDKs' `header` reads them, the ones
its success declares named again (`location` on a 201, `etag`). A write returns the resource whose
read it changed, a 201 carries the id of the part it created in its metadata, a 202 carries what it
started, and a `data` the contract types as null is a `null` of the envelope's open JSON type, the
envelope coming back whole all the same. A resource's `etag` is read from its body, as the body
states it, and never rebuilt from the header. A Data API operation returns its result type, and an
answer that lacks its operation's field is a `DataException`, the contract's `DataError`. The export
returns a `BinaryResponse`: its bytes, a `Uint8List`, with the content type the server chose, read
as `application/octet-stream` where the answer names none, as both native SDKs read it, and its
headers, which `header(name)` reads the same way, an export's `Content-Disposition` among them. An
event stream returns an `EventStream`, a `Stream` of `EventFrame`s, each carrying the operation's
decoded event as `event` and its `id`, that applies `sdk/SPEC.md` §12 itself (§4). A paged listing
is read through one generic walk over any operation the model marks with `pagination`, a `Stream` of
rows that requests a page only as the rows before it are delivered (§4). Beside each paged
operation's method the printer prints its walk, named `walk` and the operation's name with its first
letter uppercased (`walkGetItineraries`): the same path parameters and typed `query:`, a `pageSize:`
defaulting to `PageWalk.defaultPageSize`, a `maxPages:` ceiling and `options:`, answering the typed
rows. The operation's own method keeps the frozen name; the walk is a second name beside it, never a
rename. Where an operation declares no `data`, the value is the envelope's open JSON type, and where
it declares no metadata, `metadata` is the envelope's open map.

**Formats.** `format: date-time` is a `DateTime` in UTC (§4) and `format: uri` is a `Url`, as the
Data API's `URL` scalar is: an extension type over the text it holds, `implements String`, which
keeps that text as written (`transport.response.envelope`). Dart's `Uri` would write some addresses
otherwise than the wire sent them, lowercasing a scheme and a host, dropping a default port,
resolving dot segments, escaping a percent sign that begins no escape, and would refuse others, so
the printed surface holds the text and a caller reads it as a `Uri` with `Uri.tryParse` where it
needs the parts. An answer's web address is kept whatever it holds, one with no scheme included,
and never fails the answer it arrives in. One a caller builds is held to a scheme, the least
RFC 3986 calls a URI: an ASCII letter followed by letters, digits, `+`, `-` or `.`, a colon, then at
least one more character, none a line break. A value with none, a path such as `/v1/x` or a host
such as `www.example.com`, is refused with `ConfigurationException` as the printed `toJson` of a
type a request carries writes it, before any request; a type only an answer carries writes its
address back as it read it, so writing an answer's JSON never refuses what reading it kept. Every
other string format stays a `String`,
identifiers included: the Data API types the same identifiers as `ID`, so a string is the one type
an identifier has on every surface. `format: binary` is a `Uint8List`. Every integer is an `int`,
which is 64 bits on every target this SDK builds for, `int64` included, and every number a
`double`.

**Deprecation.** An operation or field marked `deprecated: true` becomes `@Deprecated` carrying the
description's first sentence, and stays for as long as the contract holds it before removal.

**A webhook delivery has one printed type of its own.** The REST surface's `webhooks` lists every
public event type with its envelope, `WebhookEvent`, and the object its `data` carries, every one
of them the admin unit's. The printer writes the admin unit's `admin_schema.WebhookEvent`, the
envelope, with `WebhookEventObject`, an open union discriminated by `object`, and
`WebhookEventType`, an open vocabulary like every wire enum; and beside them, exported from the
admin unit's barrel, one typed event per type, a class named by the
type with its dots and underscores folded to UpperCamelCase and `Event` after it
(`OrganizationMemberUpdatedEvent`), each
carrying the envelope's members and a `data`, a `WebhookEventPayloadData`, the word of both native
SDKs' `WebhookEvent.PayloadData`, whose `object` is the component the type names and whose
`previous_attributes`, the contract's name verbatim as every printed wire field is, holds the fields
the type names, and an `unknown` member holding the
envelope for an event this build cannot type, a type a later contract adds or a payload its types
do not read. They implement one abstract `WebhookEvent` class that is not `sealed`, so a type the
contract adds breaks no receiver's `switch`. The printer refuses an envelope other than
`WebhookEvent`, an object no component names, and a folded name another type already holds.

**An operation this build prints no method for is called by its declaration.** An app in the
field outlives the tag it was built against, and the contract adds operations in a minor tag, so
`Mountaya` publishes `send`, which takes an `OperationDeclaration` the caller writes from the
contract (its surface, method, `x-idempotent`, the six credential facts, `x-timeout-ms`, and
whether it declares `Idempotency-Key` and `If-Match`, `declaresIdempotencyKey` and `isConditional`
as both native SDKs spell them) with the path, query, headers, body, key and tag, and returns the
envelope with `data` and `extensions.metadata` read by the decoders the caller names; `events`,
which opens a stream by its declaration and returns its frames, each carrying an `EventRecord`, the
record's `event:`, its `data:` as text and its `id:`; `walk`, which reads a listing by its
declaration a row at a time, each row read by the decoder the caller names, as a printed walk reads
one (§4); and `query`, which calls a Data API operation by a `DataOperation` written from the
contract (its name, its input's and its result's types, its `x-timeout-ms`, the credentials it
takes and the success it answers with, as the model states them, its document, and its field tree,
`selection`, every field of its result in the SDL's order, as both native SDKs' `DataOperation`
carries it) and returns the operation's own field read by the decoder the caller names, the document
narrowed to a selection checked against the operation's `selection`, as a printed method of `data`
narrows it. A printed operation hands its tree to its own `DataOperation`, never to the call. A
fact the caller leaves out is the one no operation states, the natives' defaults: the REST surface,
not idempotent, no credential fact, no budget of its own (`timeout` `null`), no key and no
condition. A call made this way is held to every rule a printed method is, and infers nothing the
declaration does not state. Its headers, which `send` and `walk` take, a walk's on every page, as
both native SDKs' `walk` takes them, are the caller's own and may name none the client writes
itself (the credential's, `Accept-Language`,
`X-Mountaya-Client`, `Idempotency-Key`, `If-Match`, `Last-Event-ID`, `Cookie`), in any case, which
is refused with `ConfigurationException`; an `Accept` naming `text/event-stream` is refused as a
buffered call (`transport.events.method-refusal`); and a header value outside printable ASCII is
refused as every header value is (§4). `events` takes no header of the caller's, as both native
SDKs' take none: an open carries the client's headers alone, its `Accept` the one that asks for
`text/event-stream`. A stream the client knows no vocabulary for is
read as a feed: no event ends it, it is reopened after every close on a collaboration feed's
schedule, every record's `id:` moves its position, and only `reconnect` is read for what it says.

**No public signature names the transport's seam.** A printed accessor, `Studio`, `StudioItineraries`
or `Data`, holds the transport it calls through behind a private constructor, and each accessor's
file declares a function that builds it, which the barrel's `show` leaves out, so the group above it
and `GeneratedSurface` reach it and a consumer reaches it only through `Mountaya`'s getters. The
client exposes no getter for the seam either, as both native SDKs keep their transport internal.
The admin unit's `Admin` is built the same way, by the unit's extension from the transport the
core's package-scoped `ClientUnitReads.operationCaller` reads off the client (§7), so an
application calls the unit as it calls the core and never the seam between them.

**The printed surface shrinks to what an app calls.** A release build compiled ahead of time keeps
the methods an app calls and the types it builds, and drops the rest, but it cannot drop what a
registry reaches at run time. So nothing reachable from `Mountaya` holds every operation or every
type: each method names its own facts, its own field tree and its own decoder, and the tables the
facts gate and `send` read live in a library outside each package's barrel, one to a unit. The size gate, `mise run
size:check`, builds Trail, the sample app, in release for Android and iOS with `--analyze-size`
and holds what the SDK adds to it to recorded baselines, one per package (§7).

**The elements' data is printed too, into `packages/mountaya_geo/lib/src/generated/`.** The
contract holds three tables no fixture carries beside the model, under `sdk/elements/`: the words
the elements put on screen, their design tokens and the glyph table, with the notice the glyphs'
markup carries. The same printer reads them, and writes `WordBundle.elements` and
`languageEndonyms` from `words.json`, `ElementTokens` and `ElementLayout` from `tokens.json`,
`GlyphSet.marker`, `GlyphSet.control` and `GlyphDrawing.artwork` from `glyphs.json`, and
`THIRD-PARTY-NOTICES.txt` from `NOTICE` (§10); `generate:check` holds all of it. They print into Geo, renderer-free, since
the rules that read them are Geo's (`geo.i18n.bundle-resolution`, `geo.icons.glyph-parse`, and the
reading of a token under a scheme, `geo.style.theme-tokens`), and Geo builds and tests on the VM.
The types the data is made of are written by hand beside those rules, `GlyphSet`, `GlyphDrawing`,
`HexColor` and `ThemeToken`, and only `ElementTokens` is printed whole, since its members are the
table's: each token is a member spelled in lower camel case, `control-bg` as `controlBg`. The
table's `layout`, the measures of the panels, the readout and the watermark, prints as
`ElementLayout`, an abstract final class of constants spelled the same way, `panel-width` as
`ElementLayout.panelWidth`, a count of columns an `int` and a length a `double` in logical pixels:
a measure reads alike in both schemes and no consumer restyles it, so it is no `ThemeToken` and no
member of `ElementTokens`. A drawing prints its `opacity` and its `shadow`, `DrawingShadow`, and a
shape filled by a `linear` gradient prints as `DrawingPaint.linear` over a `DrawingGradient` of
`DrawingGradientStop`s, so the watermark is drawn from path data and plain numbers, as a glyph is. Every
file printing glyph markup carries the notice's licences in its comments. The printer refuses any
member a table holds that it has no place for, a word that is no string, counted word or section, a
colour that is no `#rrggbb` at an opacity from 0 to 1, a drawing's token naming no colour of the
tokens table, a drawing's opacity that is no number from 0 to 1, a shadow that is no finite offset
and blur from 0 and a colour, a gradient that is no two ends and two stops or more in order, a
measure that is no finite number or a count of columns that is no whole number above 0, a glyph set
that could not be drawn (`geo.icons.glyph-set`), and a notice with no ISC and MIT licence, so a table
the contract grows is printed whole or not at all. Every Dart file it prints names in its header the
model digest it was printed under, as the client's printed files do. Its golden files are
miniature tables', and a conformance test holds every printed word, endonym, token, glyph and
drawing to the checkout's tables.

**`schemaVersion` is generated**, a `const String` in `mountaya_client` beside the surface it
describes, **and so is `modelDigest`** beside it, the digest `sdk/SPEC.md` §11 defines of the five
files the printer reads, `sdk/model.json` and the four of `sdk/elements/`: SHA-256 over each one's
path, a line feed, its length in bytes, a line feed and its bytes, in the contract's order. The
printer computes it from the checkout it prints from, with `package:crypto`, which the client's
persisted-query digest already resolves, and writes it into every printed file's header and the
constant, so `generate:check` fails where the files on disk moved and the surface was not printed
again, and the conformance report writes the same digest, read from the same files as it runs
(§9). **So is `packageVersion`**, the packages' own version, which the printer reads from
`mountaya_client`'s `pubspec.yaml` and prints into `lib/src/generated/package_version.dart`, so
`generate:check` fails where the two differ and the version every request names the SDK by lives in
one place a release moves (§4, §10). It is printed `@internal` and no library a consumer imports
exports it, as neither native SDK publishes one: it is the transport's own, read where it writes
`X-Mountaya-Client`.

**The GeoJSON geometries are printed by their hand-written names.** The contract's `GeoJSON…`
components are RFC 7946's geometries, which `mountaya_client` declares once by hand as
`GeoJsonGeometry` and its seven members, `GeoJsonPoint` to `GeoJsonGeometryCollection`, the
acronym written as a word (§5), as `sdk-kotlin` writes them. A printed type naming one names the
hand-written type itself, as `sdk-kotlin`'s printer does, and no alias of the contract's spelling
is printed: `GeoJSONPoint` beside `GeoJsonPoint` would be one type under two names that differ in
case alone. A printed `UrlTemplate` fills its placeholders with `filled(values)`, the word of both
native SDKs.

## 4. Transport behaviour

Everything here is `sdk/SPEC.md` §1 to §6, §12 and §13 resolved to Dart. A rule the contract states
is named by its capability and not restated; what follows is what it means in this language. Every
network call returns a `Future` or a `Stream`, and there is no callback API beside them: a second
surface is a second thing to keep in step.

**The client is `Mountaya`.** The TypeScript, Swift and Kotlin clients carry the name, so one README
sentence reads the same in every SDK. Dart has no deinitializer, so `close()` ends what the client
holds, its subscription to the session engine and its hold of the HTTP client every client handed
none shares (below), and a client is closed by whoever constructed it. A `Client` a consumer handed
it is the consumer's, and `close()` leaves it open. What the map's own requests carry is the client's to say: it publishes `language`, the tag
it sends as `Accept-Language`, and `mapRequestHeaders(Uri)`, the headers a request a renderer makes
for itself carries where it is the Tile API's, `X-Mountaya-Client` among them, and `null` where it
is not, refusing with `ConfigurationException` a session token or a visitor's `Cookie` read now that
no header carries, as a request of the client's own refuses it. Two more reads are the elements
package's alone, package-scoped as both native SDKs keep them internal (§7): `credential`, the
credential the client was handed, and `mapHeaderChanges`, a stream told each time the headers
`mapRequestHeaders` answers change, which a renderer that takes headers as values sets them again
from (§8): as the session engine the credential carries mints a token, and as a read the client
makes, for a request of its own or for `mapRequestHeaders`, of a session token a function answers,
or of a share link visitor's cookies for an address of the Tile API, answers otherwise than the read
before it. A function and a cookie source are read only where a request asks, so a change no request
reads is told at the next read. A third, `readMapAddress`, reads an address of the Tile API a map
fetches for itself through the transport every operation is called through, a `GET` answered with
bytes under the credential every such route declares, the client's retries, budgets and error
ladder among it, and refuses an address outside the Tile API: the readout reads the elevation
source's TileJSON at the catalogue's address and its tiles at the template it states so (§8). A
fourth, `organizationReadBudget`, answers one attempt's budget of the map's organization read,
which the watermark waits for at most (§8). Dart has no package access, so the four are an
extension, `ClientMapReads`, declared in the client's library beside `Mountaya` and exported by no
library a consumer imports.

**Base URLs.** Each surface has its own default origin, and a client overrides each one
independently (`transport.base-urls`). An override is an absolute address: one with no scheme, a
path such as `/tiles` or a host alone, names a place only against a page's own origin, which an app
and a server have none of, so `BaseUrls` refuses it with `ConfigurationException` as it is built,
the refusal quoting no address, as `sdk-kotlin` refuses one.

**Every request names the SDK that made it** (`sdk/SPEC.md` §1). The transport writes
`X-Mountaya-Client: mountaya-dart/<version>` on every request it makes, an operation that takes no
credential, a file, a walk's every page, a Data API call and every event stream's open included, and
`mapRequestHeaders` answers it beside the credential, so the elements package sets it on every Tile
API request MapLibre makes, the headers it falls back to while what the client read is refused
included (§8). The header's name and value, `clientIdentityHeader` and `clientIdentity`, are
package-scoped like the map's reads above, and `<version>` is `packageVersion`, the packages' own
version, never `schemaVersion`. The printer prints `packageVersion` from `mountaya_client`'s pubspec
(§3), so `generate:check` holds the two to one another, and `mise run version` writes the version
into the pubspecs and prints it again in the commit the release tags (§10). The header is the
client's, as `Accept-Language` is: no method takes it, `send` refuses a caller's header of its name,
in any case, with `ConfigurationException`, and `events` takes no header of the caller's.

**Language.** A client is configured with its language once, and no method takes one: it rides
every request as `Accept-Language`, an operation that takes no credential included, and every event
stream's open, held to the same header rules as a credential (`transport.credentials`). A client
given no language sends `Accept-Language: *`, which asks for no language in particular, the
credential's projection carrying it as it carries a language (`transport.credentials`), so neither
`dart:io` nor an injected platform client writes the device's language for it. A map given no label language of its own takes the client's, and the device's
where the client names none, for its labels alone (§8).

**Credentials.** One `abstract final class Credential` with a subclass per shape, so a combination
prose cannot prevent is unrepresentable. Each subclass is named by its variant before its owner,
`PublishableCredential`, `SecretCredential` and `ShareCredential`, the flattening §5 gives the
native SDKs' `Credential.publishable`, `.secret` and `.share`, and `sdk-typescript`'s exact names:

| Shape | Sends | Carries | Why this shape |
| --- | --- | --- | --- |
| publishable key | `pk_` as `X-API-Key`, and `sess_` as `X-Session-Token` where a session token is given | the key, and optionally a session token: a value, the session a mint answered, a function answering one per request, or a source that keeps one fresh | a session token ACCOMPANIES a publishable key, so it rides here; sent alone it is a 401 |
| secret key | `sk_` as `X-API-Key` | the key | minting session tokens, server-side only, through `postSession`, the admin unit's; exported only to a Dart server or tool, below |
| share token | `share_` as `X-Share-Token` | the token, and optionally a cookie source that answers the visitor's own `Cookie` header per request | a share token REPLACES a key, so it is a shape of its own with nothing beside it: sent both, the server reads the key and ignores the token |

- **Closed, and never exhaustive.** `abstract final` keeps every shape in this library, and leaves a
  consumer's `switch` over a credential with a default arm: a `sealed` class would ask a Flutter
  app's exhaustive `switch` to name the secret-key shape, which a Flutter build cannot name
  (below).
- **Written in one line.** Each shape and each kind of session token is a factory constructor, so a
  call site reads with Dart's dot shorthands:
  `Mountaya(credential: .publishable(key: 'pk_…', sessionToken: .source(sessions)))`. A session token is
  `.value(token)`, `.function(read)` or `.source(source)`, a `SessionTokenEngine` or any
  `SessionTokenSource`, which answers a token per request with the `userId` it names, where it knows
  one; and a minted one is `.minted(session)`, carrying the `rest_schema.Session` `postSession`
  answered, its token, its expiry and the `user_id` it was minted for. `source` and a minted
  token's `Session` are the native SDKs' shapes, and so is `token`, which every kind reads: the
  token a request sent now would carry, a function's answer and a source's snapshot read afresh.
- **No header names a user.** The user an operation acts as is the one its session token was
  minted for, and an `X-User-Id` a client sends is ignored, so none is sent. Each operation's
  generated facts carry its `x-acting-user`, `required`, `optional` or `none`. Where the token comes
  from `SessionTokenEngine`, whose snapshot reports the `user_id` each token was minted for, an
  operation declaring `required` called while the engine holds a token minted without `user_id` is
  refused with `ConfigurationException` before any request. A token given as a value or a function
  does not tell the client whom it names, so that request goes out for the server to decide.
- **What an operation declares decides what it refuses, never its method.** A secret key where a
  secret key does not authenticate the operation, a share token where it declares none, reads
  included, and no session token where every requirement names one are each refused with
  `ConfigurationException`; an operation that takes no credential is sent none and refuses none. A
  share token that asks for the visitor's cookies is the one exception on a read: such a read rides
  the visitor's own session alone, with no `X-Share-Token`, as `transport.browser.cookie-mode`
  describes, even where its operation requires a session token, since a session the visitor's
  cookie holds is plain to the server alone, and a write under it is still refused. A key or a token that is empty or whitespace is
  a missing credential, and a member holding a control character or a character outside printable
  ASCII, Latin-1's letters included, is refused, since a header carries printable ASCII alone
  (`sdk/SPEC.md` §1). `transport.credentials` proves the projection and every refusal.
- **The local check is the prefix, never the length.** A wrong prefix on any credential is a
  `ConfigurationException` before a request leaves the process. A length check would be a second
  copy of the server's format, and the day the format widens it refuses a key the server accepts.
- **A credential prints each key and token by its prefix alone** (`SecretCredential(sk_…)`) through
  `toString`, because a credential is what a developer prints while setting a client up.
- **One factory from the separate parts**, the unnamed `Credential(publishableKey:, sessionToken:,
  shareToken:)`, as both native SDKs name it with no word of its own, applies "a share token
  replaces the key" itself. A caller holding a key from configuration and a share token
  from a link does not write the precedence rule, so no two apps write it differently; the
  fixture's `share-token-wins-over-a-key-beside-it` runs through it. A secret key is never one of
  the parts.
- **The secret key cannot be built into a Flutter app.** The core's barrel reaches the secret-key
  credential through one conditional export whose default is the server library and whose one
  clause takes an empty stub wherever `dart:ui` is available, and the admin unit's barrel reaches
  `constructWebhookEvent` (below) through one of its own, written alike in each package:
  `export 'src/server/server.dart' if (dart.library.ui) 'src/server/server_stub.dart';`.
  Every Flutter app has `dart:ui`, so a Flutter build on a phone or a tablet compiles against the
  stub and refuses a call to the secret key, `Method not found`: a compile-time barrier, where a
  run-time check would ship the credential and hope. The Dart VM keeps both, because servers and
  command-line tools run there, mint session tokens and receive deliveries. The secret key stays in
  the core, since it is a credential and the core's rules read it, and the one operation it
  authenticates, `postSession`, is the admin unit's. The default is the
  server library, not the stub, because the analyzer reads a conditional's default URI: a server's
  editor then offers the names it runs, where a stub as the default would show them undefined, and a
  Flutter app's editor offers them too while its build refuses them, which the outside-in consumers
  hold (§7). This SDK publishes no browser target, so the contract's run-time refusal for a browser
  is not written here and `transport.browser.secret-key` is scoped (§11); the prefix check and the
  server-only guidance remain. A consumer who imports the credential from `lib/src/` has stepped
  past the barrier on purpose.
- **A request waits for a first session token on its way.** A request made while the engine holds
  no token and reports a mint in flight, to an operation a session token can ride on, waits for it,
  bounded by the call's `AbortSignal` and its attempt budget, and is sent with the token once there
  is one. Once the engine reports none on its way, the request goes out under the key alone, and an
  operation that requires a session is refused with `ConfigurationException` carrying the failed
  mint's error as its cause; a wait the budget ends is a `ConnectionException`
  (`transport.session.first-token`).
- **No cookie rides a key, and none is ambient** (`transport.browser.cookie-mode`, run and not
  scoped). The transport writes the `Cookie` header itself where the rule says a request asks for
  one, and nowhere else: under a share token that carries a cookie source, the source answers the
  header for that request, and nothing is sent where the operation takes no credential. A read that
  declares no share token is sent the cookies alone and not the token, one whose operation requires
  a session token included, which the server judges, and a write under such a token is refused
  locally, as every write under a share token is (`transport.credentials`). A read is an operation
  declared one, `CredentialDeclaration.isRead`, which the transport declares for every Data API
  query it sends over its `POST`, or a request sent with `GET`, `HEAD` or `OPTIONS` in any letter
  case, ASCII's letters alone folded (`isReadRequest`), and every other request is a write.
  `Credential.headers` takes the call's method for that reason, `GET` where it is left out.
  `dart:io`'s
  `HttpClient` keeps no cookie store; a platform client a consumer hands the client may keep one, so
  the client's documentation names the configuration that keeps none (an ephemeral session for
  `CupertinoClient`). A native app holds the visitor's session wherever it chose to keep it, a
  WebView's cookie store or its own, which is why the source is the app's to give rather than a jar
  the client reads. The capability's name says browser, and the rule it holds is the same here;
  `sdk-swift` and `sdk-kotlin` resolve it the same way.
- **No redirect is followed.** Every request is sent with `followRedirects` off, and a 3xx is
  answered as the `ApiException` its status maps to. `dart:io` follows a redirect on a `GET` or a
  `HEAD` by default and, crossing to another host, strips `Authorization` and `Cookie` but copies
  every other header, so `X-API-Key`, `X-Session-Token` and `X-Share-Token` would reach a host the
  contract never named. A transport test holds a cross-origin 302 to sending none of them. Both
  native SDKs follow no redirect.

**Session engine.** `SessionTokenEngine` in `mountaya_client`. It never mints itself: minting
exchanges a secret key, so the engine takes a `mint` function that calls the application's own
endpoint, a server that calls `postSession` through the admin unit, which answers what
`postSession` answers, a `rest_schema.Session`, a component the core keeps: the token, its expiry
and the `user_id` it was minted for, as both native SDKs' `mint` answers it. `mint` is settable, as
both native SDKs' is: the next mint calls the function set, and setting one mints nothing, so a
function rebuilt on every frame calls the endpoint no more often.

- **Refresh happens before expiry, never after a 401**, because the request that discovers an
  expiry is the one the user is waiting on, and because an event stream opened with a token ends
  when that token expires (`sdk/SPEC.md` §12): the stream is reopened with the next one.
- **One writer, and a synchronous snapshot.** The transport reads it on every request and the map
  sets its headers from it on every change (§8), and neither can await. It carries the token, its
  expiry, the user it names, whether a mint is in flight and the last error, as one immutable value
  replaced on every change rather than mutated.
- **A listener is told the snapshot it listened at, then each change**, as both native SDKs tell a
  subscriber. `subscribe()`, the contract's word for it, answers a broadcast `Stream` that gives
  every listener a subscription of its own, so one that falls behind, its subscription paused,
  holds back no other, and holds the newest
  snapshot alone, which it is handed once it resumes, as `sdk-swift`'s newest-one buffer and
  `sdk-kotlin`'s `StateFlow` hand it. A listener that keeps up is told every change in order, one
  microtask after it. Subscribe plus snapshot is the shape `transport.session.observable` proves.
  The client's own subscription tells `mapHeaderChanges` only a snapshot that differs from the last
  one it read, so the one it listened at changes no header.
- **The listeners are the lifecycle.** Minting runs only while something listens, and the last
  subscription cancelled parks it: a credential nothing holds is not worth a call to the
  application's endpoint. A `Mountaya` whose credential carries the engine listens for as long as it
  is open, so a headless app that never renders still keeps its session fresh.
- **A mint the application cancels is not minted again** (`transport.session.refresh`). Dart's
  futures carry no cancellation of their own, so a mint the application cancels throws one of three
  things: an `AbortedException`, the reason an `AbortSignal` aborts with where its abort names none;
  the reason of its own a caller aborted an `AbortSignal` with, which the signal marks as it aborts,
  so the engine tells it from the same object thrown as a failure; or `package:http`'s
  `RequestAbortedException`, which a request settles with once its `abortTrigger` fires. A reason
  Dart cannot mark, a number, a string, a boolean or a record, reads as a failure, and so does a
  `TimeoutException`, whoever aborted with it (below). A cancellation ends
  that run of minting as the snapshot's last error, the token held before it kept and nothing
  minting, so a request waiting for a first token goes on at once and one that requires a session
  is refused with it as the cause; the next mint is a `refresh`'s, a new listener's or an
  `enable`'s. Every other failure is a failed mint, minted again on the schedule's floor, each
  consecutive one doubling the wait up to the margin, failed mints and spent tokens counting in one
  run that a token the schedule arms a timer for ends (`sdk/SPEC.md` §6): a `TimeoutException`
  among them, which
  `Future.timeout` throws and `AbortSignal.timeout` aborts with at a deadline the application set on
  its own call, since a call that ran past its deadline failed like any other. The engine's own stop, a refresh, a disable or the last listener leaving, lets
  a mint in flight go, and what it answers lands nowhere.
- **Disabling clears the token, its expiry, its user and the last error**, so a signed-out user's
  credential cannot be read off the snapshot.
- **Replacing `mint` does not re-mint.** A function built inside a widget's `build` is a new
  closure every frame, and an engine that re-minted on each one would call the endpoint on every
  rebuild.
- **The schedule is the contract's** (`transport.session.refresh`). The margin is proportional and
  capped; a delay under the floor is not armed, and each consecutive spent token doubles the wait up
  to the margin; an expiry that does not parse takes the flat margin, which the rule answers and no
  mint reaches, since a `Session` holds a parsed `expires_at` and an answer whose expiry does not
  decode fails as its mint; the wait is an absolute instant walked down in `Timer` hops that re-read
  the clock, and a hop is not a mint.
- **The schedule reads the expiry the mint returns.** A token lives at most five minutes, and one
  minted moments earlier for the same key may come back with less of that left, so a schedule that
  assumed a full lifetime would refresh late.
- **Resuming is the hop rule's job.** A mobile operating system suspends an app's isolate, and a
  `Timer` armed for a deadline measures time the process may not have been running; the next hop
  re-reads the clock, sees the deadline passed and mints.

**Time and chance are seams.** The client reads the time through `package:clock`'s `clock`, which a
zone overrides, so a consumer's test drives retries, the session schedule and a stream's stall with
`fake_async` and no wiring; and it draws through a random-source seam, so a test pins the jitter
and the keys it draws. Both are published, as both native SDKs publish theirs, so a consumer's test
scripts the client the way the conformance runners do.

**Cancellation is an `AbortSignal`.** Dart's futures have no cancellation of their own, and a
`Future` cannot be asked whether it has already completed, so a call's options take an
`AbortSignal` of this package's, one object shaped like the cancel tokens Dart developers already
know: `abort([reason])`, `isAborted` and `reason` read synchronously, and `whenAborted`, a future
that completes when it aborts, with `AbortSignal.timeout`, `AbortSignal.any` and
`AbortSignal.fromFuture` to build one from a deadline, from several or from a future a caller
already holds. A call aborted before it starts arms no timer and sends nothing; an abort during a
request aborts it, the transport handing `whenAborted` to `package:http` as the request's
`abortTrigger`; and the call settles by throwing the signal's own reason, never wrapped and never a
class of the ladder, since a caller's cancellation is not a failure of the API, and never a
`ConnectionException`, which is retried, and a retry after the caller left is a request nobody is
waiting for. An abort that names no reason throws the signal's default one. A `Stream` the client
returns is withdrawn by its signal too, an event stream as a walk is: the open or the page in
flight is aborted, the wait before the next ends, the body being read is let go, and the stream
ends with the signal's reason, a signal already aborted as it is listened to making no request; it
is also cancelled by cancelling its subscription. Whatever registers on a caller's signal is
removed once it is done with it, since one signal may outlive many calls: a call, a walk and a
stream let the signal go however they end, and a signal `AbortSignal.any` combines lets every
signal it was built from go once it aborts, however it aborts.

**Retries.** `sdk/SPEC.md` §2 exactly, proven by `transport.retry.eligibility`,
`transport.retry.backoff`, `transport.retry.timeout`, `transport.timeout.budget` and
`transport.idempotency.*`.

- **What is repeated.** A 429 always but a ceiling's, coded `LIMIT_REACHED`, which names no wait and
  settles at once as a `RateLimitException` whatever the operation declares and whatever the
  attempts left; a 409 coded `IDEMPOTENCY_KEY_IN_USE` where the request carried a key, counted
  against no attempt; a 502, 503, 504 or a network failure where the operation declares itself
  idempotent, which on REST is its `x-idempotent` and on the Data API is every operation, or where
  the request carried a key. A 412 and a 409 coded `IDEMPOTENCY_ANSWER_UNAVAILABLE` are never
  repeated.
- **One `Idempotency-Key` per write call.** A call to an operation that declares the header sends
  the key its caller passed, or else a version 4 UUID drawn once, before the first attempt, and the
  same key on every attempt. The draw goes through the random-source seam, whose platform
  implementation formats the UUID from sixteen bytes `Random.secure()` draws. `Random.secure()`
  throws `UnsupportedError` where the runtime has no cryptographic source, and there the write is
  sent with no key rather than one drawn from a weaker source. A key passed to an operation that
  declares none is not sent, and a key no header can carry is refused before any request.
- **The delay is a uniform draw from zero to a capped exponential**, and a `Retry-After` value, read
  in both of its spellings and ignored where it is neither (`transport.errors.retry-after`),
  replaces it with its seconds plus a uniform draw of up to one second. An HTTP date's distance is
  rounded up to whole seconds, so a caller never comes back early. A count past 64 bits is neither
  spelling, and a count a `Duration` cannot hold, 9,223,372,036,855 seconds or more, reads as the
  longest wait one holds, 9,223,372,036,854 seconds, its draw adding nothing past it, so the wait
  fits no budget and the call settles with its error, as both native SDKs settle it, rather than
  wrap into a wait of another length. The client honours one wherever it comes from and never
  waits for one that does not come.
- **Every wait of a call comes out of one budget.** A wait is taken only where it fits what the
  waits before it left; one that does not fit is not taken, and the attempt settles with the error
  its status maps to, carrying the seconds the answer named.
- **Each attempt has its own budget**: the call's own where it names one, else the larger of the
  client's and the operation's `timeoutMs` plus five seconds, so a Data API attempt waits 35 seconds
  by default. The transport holds it as a deadline of its own and aborts the request when it
  passes, because `dart:io`'s `connectionTimeout` bounds only the connection. An attempt that
  spends it is a `ConnectionException`, repeated as one.
- **The defaults are the contract's**: two attempts after the first, a 500 ms base, a 30 s ceiling,
  a 60 s wait budget and a 30 s attempt budget, every duration a `Duration`. The first four are
  `RetryPolicy`'s, its `waitBudget` among them, and the attempt budget is the client's `timeout`,
  30 seconds where it names none, the value `Mountaya`'s signature states rather than a constant
  of its own, as neither native SDK publishes one; a call sets its own through `RequestOptions`,
  `retry` and
  `timeout`, as both native SDKs name them. A negative wait budget and a timeout of zero or less are
  refused with `ConfigurationException` before any request.
- **The wait races a `Timer` against the call's `AbortSignal`**, so an abort settles during the
  delay rather than after it, and a signal already aborted settles before any timer is armed
  (`transport.retry.interruptible`).

**Limits are reported, never counted against.** `RateLimit-Policy` and `RateLimit` are read into
one policy per String member, in the order the answer lists them, each with its name, quota,
window, what is left and when it resets, and a field that does not parse is ignored whole
(`transport.ratelimit.parse`). Every figure is read in 64 bits, as a Structured Field integer
reaches fifteen digits, and a window or a reset a `Duration` cannot hold reads as the longest one
holds, 9,223,372,036,854 seconds, never as a wrapped one. The state rides every error the API answered and reaches the
`onResponse` hook a client may be given, which is told of every attempt an answer came back to: the
operation, the surface, the status, the attempt, whether the answer was replayed for a key, the
request id and the rate-limit state. The hook runs in a guarded zone that drops what it throws,
synchronously or later, so nothing it does changes what the call answers. A client delays no
request on what the state says, since an organization's figures are its agreement's and the API is
what holds them.

**Errors.** `sdk/SPEC.md` §3's ladder, under one root, `MountayaException`:

| Contract class | Dart |
| --- | --- |
| `ApiError` | `ApiException`, the level every status extends; a status with no class of its own is an `ApiException` itself |
| each row that carries a status | a subclass of `ApiException`, `BadRequestException` through `ServerException`, the contract's name with `Error` replaced by `Exception` |
| `IdempotencyKeyInUseError`, `IdempotentAnswerUnavailableError` | `IdempotencyKeyInUseException` and `IdempotentAnswerUnavailableException`, each extending `ConflictException` |
| `ConnectionError` | `ConnectionException` |
| `ConfigurationError` | `ConfigurationException` |
| `SelectionError` | `SelectionException` |
| `DataError` | `DataException`, an `ApiException` carrying the success status its envelope came under |
| `WebhookSignatureError` | `WebhookSignatureException`, of the family and not an `ApiException`, carrying its `reason`, which the admin unit's barrel publishes and the client's leaves out (§7) |

- **The suffix is `Exception`, one rule applied to every class**, as `sdk/SPEC.md` §3 lets an
  ecosystem whose word for a failure a caller handles is not `Error` write, and as `sdk-kotlin`
  writes it; the registry records the spelling, and it is no divergence. In Dart an
  `Error` is a program failure that Effective Dart tells a caller never to catch, and an
  `Exception` is a failure a caller is meant to handle; a catchable API failure named `...Error`
  tells a Dart reader the opposite of the truth. Every class implements `Exception`.
- **Catching `ApiException` catches every error the API answered**, which is the contract's base: it
  separates a failure of the API from a bug in the calling program. A `DataException` is one, an
  error the API answered under a 200. A `WebhookSignatureException` is not: no API answered it.
- **The classes are the contract's rows.** Each 4xx has its own, 405, 412 and 413 included, the
  whole 5xx range has one, a 402 is one `BillingException` whatever its entries carry, and a 429 is
  one `RateLimitException` whatever its entries carry. A ceiling, the seats, the published
  itineraries or the published zones an arrangement allows, the webhook endpoints an organization
  may hold, the invitations it may have waiting at once or the itineraries a personal space keeps,
  is the 429 coded `LIMIT_REACHED`: its `metadata` names the ceiling with what it allows and what is
  held, it names no wait, so its `retryAfter` is `null`, the client never repeats it, and a caller
  tells it from a limit counted over a window by its `code`, never by the wait it lacks. A 402 is
  only a product not held or billing, and a 403 only forbidden. The two 409s that answer an
  `Idempotency-Key` extend `ConflictException`, so a caller that catches a conflict catches both, as
  the contract's ladder draws them.
- **The ladder is closed and never exhaustive.** Dart's class modifiers hold a hierarchy per
  library, so the ladder is one library, its classes in `part` files of it, and every class in it is
  `final`, or `abstract final` for a level a caller never constructs: nothing outside it extends or
  implements one. None is `sealed`, so no consumer's `switch` over them is exhaustive, and a class a
  later contract adds breaks none. A consumer's test constructs the failure it means to handle
  through each class's public constructor. Every row is here, the one the admin unit raises
  included: no class of another package can extend the root, so `WebhookSignatureException` is
  the ladder's, and `on MountayaException` catches a refused delivery as it catches every other
  failure, whichever package publishes the class (§7).
- **A body that does not decode is the base `ApiException`**, carrying the answer's status, its
  request id and its rate-limit state, with the decoder's failure as its `cause`
  (`transport.errors.ladder`): a `FormatException` or the `TypeError` of a failed read never
  reaches a caller, and a declared timestamp the anchor refuses raises it too (§3). A web address
  never does: an answer's is kept as the text the wire sent, whatever it holds.
- **Every class declares the contract's name as data** (`'PreconditionFailedError'`), which is what
  a fixture's `expect` names and what the runner compares. A Dart caller writes `on` and `is`, which
  stay sound, since a program holds one copy of each library and an obfuscated build keeps a type
  test's meaning when it renames. What a release build made with `--obfuscate` renames is a class's
  printed name, so `runtimeType.toString()` is not the contract's name there, and the two
  predicates the contract asks an SDK to publish, whether a value is an error of the family and
  whether it is one the API answered, read the declared name rather than the type
  (`transport.errors.structural`): the name any `NamedException` declares, the interface every
  class of the ladder implements and a type of the caller's may implement too, so a failure
  rebuilt by code of its own on the far side of a boundary is recognised by the name it was raised
  under.
- **What an error carries is the contract's list** (`transport.errors.envelope`,
  `transport.errors.request-id`, `transport.errors.idempotency-key`). An `ApiException` carries the
  status, every envelope entry, the classifying code (the first entry's), both an `ApiErrorCode`
  (§3), `hasCode`, which answers whether any entry carries a code, the first or another, since a
  refusal may name several at once, `extensions.metadata`
  exactly as sent, the wait a `Retry-After` named as a `Duration` of whole seconds, the
  `X-Request-Id` exactly as sent and the rate-limit state, each `null` where the answer carries
  none. A field path is a list of `String` keys and `int` indices, and an index stays an `int`. A
  precondition failure carries the resource's tag now, an answer that cannot be given again carries
  that answer's status, `Location` and `ETag`, and a key still in use carries the key. Every error a
  keyed call raises carries its key, whatever the error, from the moment the key is fixed, so the
  key lives on `MountayaException` itself.
- **A message ends on what to do next.** Each class's message ends on the step `sdk/SPEC.md` §3
  names for that failure, word for word, so a developer reading a log reads the same advice in
  every language (`transport.errors.envelope`).
- **An underlying exception may ride along as the `cause`**, with its stack trace, for diagnostics:
  a `SocketException`, a `ClientException`, a `FormatException`. It is never the type a caller
  matches on, since matching it would tie a caller to how this SDK happens to be built.

**Dates.** `sdk/SPEC.md` §4's anchored rule, decided by declared type as the contract decides it: a
property the bundle declares `format: date-time`, and the Data API's `DateTime` scalar, are a
`DateTime` in UTC, and every other string stays a string, nothing inside an object the contract
leaves open included. The anchor is checked before `DateTime.parse` sees the value, because that
parser also takes a date alone and a space where the `T` goes, which the contract's anchor does
not. `transport.dates.reviver` runs against that one parse. A `DateTime` holds microseconds, and
the parser truncates a longer fraction to six digits, which is the precision the decoder keeps. A
declared value the anchor does not take is no instant and fails the decode of the answer it arrived
in, with the error a body that does not decode raises, the base `ApiException`, as the contract has
every SDK raise it. The anchor is published as
`parseTimestamp`, as `sdk-swift` publishes it, so a rule that holds a timestamp as text reads it as
the wire is read, as Geo reads a place's `date` field (§8).

**Field selection.** The field tree is generated beside the operations, in the SDL's order. A
selection is validated against it before the request is built, and a field outside it throws
`SelectionException` at the call rather than failing at the server; an absent selection sends the
generated full document unchanged. Dart cannot compute a result type from a selection, so `select`
narrows the document and not the type (§11): the result type is returned whole, which is why every
field of a Data API result type is nullable in Dart, since a field the caller did not select is
absent from the response and a non-nullable field would fail the decode.

A selection is a `FieldSelection`, written the way the contract writes one, `true` selecting a
field whole: `{'routes': {'distance': true}}`. One type serves the generated tree and the caller's
narrowing, and a Data API operation's generated description carries its name, its input type and
its tree and prints its document from them, which a test holds to every document `sdk/model.json`
carries. The narrowed document is printed in the tree's order, whatever order the caller wrote, so
two selections of the same fields send the same bytes and the same digest
(`transport.data.selection`). An object selected with `true` is selected whole, with every field of
its subtree as the full document prints it. A value given fields, an empty block among them, and a
selection or a block that names nothing are refused with `SelectionException` as a field outside the
tree is.

**Persisted queries.** The digest is SHA-256 over the document's exact UTF-8 bytes, hex-encoded in
lowercase, from `package:crypto`, which is pure Dart and so one implementation on every target
(`transport.data.apq-digest`). A digest-only request's refusal is read before the rule that a 200
carrying errors is a failure. A server answering "not implemented" opts the transport out for its
lifetime, an answer carrying both that and a request to register the document reads as "not
implemented", and `GRAPHQL_VALIDATION_FAILED` with the message `no operation provided` reads so only
on a digest-only attempt; a rejected digest is dropped rather than remembered, because memoising a
failure turns one bad moment into a permanent opt-out (`transport.data.apq-refusal`).

**A stream the client returns reaches the request it reads.** A paged listing and an event stream
are each a single-subscription `Stream` built on a `StreamController`, never an `async*` generator:
a generator sees a cancellation only at its next `yield`, so a subscription cancelled while it
awaits a page or a frame would hold the socket open for as long as the network takes, and it
exposes no pause to reach the network with. The controller's `onCancel` aborts the request in
flight, and its `onPause` and `onResume` pause and resume the response body, which under `IOClient`
is the socket's own backpressure, and the clocks that time the stream.

**One walk reads a paged listing.** Every operation the model marks with `pagination` is read
through one generic walk, which requests a page only once the rows before it are delivered. It
replaces the `limit` and `cursor` of the caller's `query`, sends the rest of it, filters and `sort`
included, on every request, and resumes from a `cursor` the caller's `query` holds. It follows a
page that holds fewer rows than asked, or none, for as long as a `next_cursor` names one; it stops
at a null `next_cursor`, at a ceiling on requests the caller states, which raises nothing, or at a
cursor it has already sent, which raises the base `ApiException`. A page size outside 1 to 100 or a
ceiling under 1 is a `ConfigurationException` before any request. A cancelled subscription requests
no further page, an aborted signal ends the stream with the signal's reason, and however the walk
ends it lets the caller's signal go (`transport.pagination.walk`). The same walk is published as
`PageWalk`, the name the registry gives it and both native SDKs publish: a single-subscription
`Stream` of rows over a listing a caller pages through itself, handed its typed query, a
`PagedQuery`, and a function calling the page method with the query the walk wrote and the signal
the walk aborts once its subscription is cancelled, so the printed walks, `Mountaya.walk` and a
walk of the caller's own read one rule. A page's default size and its largest are
`PageWalk.defaultPageSize`, 50, and `PageWalk.maxPageSize`, 100, where both native SDKs keep them.

**A conditional write sends the tag its caller names.** `ifMatch:` is sent as `If-Match` exactly as
given, on every attempt of the call, and the client never writes a tag the caller did not name,
whatever tag it has seen. A tag no header can carry is a `ConfigurationException` before any
request. A 412 is a `PreconditionFailedException` carrying the resource's current `ETag`, and it is
never repeated: the caller reads the resource again and decides what the write should be now
(`transport.conditional.if-match`).

**An event stream is a stream, from open to end.** The generated stream methods, and `events` for a
declaration (§3), are the only way to open one, each answering an `EventStream` whose frames are
`EventFrame`s, the decoded `event` and its `id` as both native SDKs carry them, and an `EventRecord`
the event of a stream opened by its declaration. The transport refuses a buffered request whose
`Accept` names `text/event-stream` before its first attempt (`transport.events.method-refusal`),
and an open's `Accept` is the client's: no stream method takes a header of the caller's, `events`
included, as in both native SDKs, so every open asks for `text/event-stream`, and the transport
refuses an `Accept` handed to an open, in any case and whatever it names, with
`ConfigurationException` before any open, as it refuses `X-Mountaya-Client`. A frame is read by
the Server-Sent Events rules the contract states, the bytes decoded by a chunked UTF-8 decoder so a
character split between reads arrives whole (`transport.events.framing`). The open waits one
attempt budget, and once the answer has arrived a stream that delivers nothing for
45 seconds is a `ConnectionException`; the time a listener's own handler holds a frame is the
listener's, so the silence clock runs only while the stream waits on the network and stops while
its subscription is paused (`transport.events.stall`). A failed open is an error of the ladder,
carrying its request id (`transport.events.open-errors`). When a stream ends, when it is reopened,
after how long and from which record are `sdk/SPEC.md` §12's (`transport.events.terminal`,
`transport.events.reconnect`), read by the union its events are, an agent run's or the
collaboration union, as both native SDKs read them, never by the operation that opens it, so a
stream of the collaboration union a later contract adds is a list stream; one opened by its
declaration is read by the union this build prints its stream with, and as a feed where it prints
none. Every member of a union this build prints is an ordinary event, handed on and moving the
position, unless §12 names its part, `done`, `reconnect`, and a collaboration feed's snapshots and
live frames: the printer writes, beside the surface and for the transport alone, the union each
stream operation reads its events as and every member of that union, so a member a later tag adds is
read the day the surface is printed again, and no part is waited for by a hand-written list. An
event the build does not print is passed over. The stream applies them itself, waits for a first
session token
before a reopen as a request does, sends the position of the last record it handed on as
`Last-Event-ID`, and ends when its subscription is cancelled, or with its signal's reason when the
signal of the `RequestOptions` it was opened with aborts (above). A position no header carries,
an `id:` outside printable ASCII, ends the stream with `ConfigurationException` before the reopen
that would send it, as a credential refused locally does, rather than fail as the reopen is
written and be reopened without end.

- **Progress counts the frames an open delivered**, every record that carried data but a
  `reconnect`, passed over or not: more than one on an agent run's stream; on a collaboration feed
  any past the snapshots each kind of which leads an open once; and on an editor stream any but the
  `presence.join` of the reader's own member, wherever it comes. That member is the user the
  session token names as the open is made, a minted session's `user_id` or a source's `userId`, and
  where the token names none, a token given as a value or a function, the user the stream is told
  it is read as, by `readingAsUser`, a second call replacing the first. `readingAsUser` is an
  extension on `EventStream<CollabStreamEvent>` alone, so it is there on the three collaboration
  streams and naming a user on an agent run's stream or on one opened by its declaration does not
  compile, as in both native SDKs. A reader that can name neither counts every `presence.join`. A
  `reconnect` is handed to no reader.
- **A reopen waits on §12's schedule, or what its open named.** A 429 or a 503 naming its wait in
  `Retry-After` is waited out with a draw of up to a second above it, the draw alone for 0 seconds,
  on either stream, and it still doubles the ceiling. An agent run's open answered 503 neither adds
  to the six nor clears them: those opens are held to two minutes from the first since the last
  progress or `reconnect`, measured on the client's clock, an open that failed otherwise in between
  neither restarting that time nor counted toward it, and an open answered 503 two minutes or more
  after that first stops the reader, which throws its `ServerException`. Progress and a `reconnect`
  reset both the count and the two minutes. A failure the reader reopens after is shown nowhere
  public; only one that ends the stream is thrown.

**A webhook delivery is verified before it is read** (`transport.webhooks.verify-signature`).
`constructWebhookEvent(rawBody, signatureHeader, secret, {tolerance, now})` takes the body as a
`Uint8List` or a `String`, read as its UTF-8 bytes, the request's `Mountaya-Signature` or `null`,
the endpoint's secret, a tolerance of 300 seconds unless the caller names another, and the
receiver's time, the client's clock seam unless the caller names one, as `sdk/SPEC.md` §3 lets a
receiver state the instant it judges by; it is synchronous,
since nothing it does waits. It is the admin unit's, with the verification and the printed events,
and exists on the Dart VM alone, behind the unit's conditional export: a delivery is received by a
server, and the endpoint's secret never ships in an app. Its refusal, `WebhookSignatureException`
with its `reason`, a `WebhookSignatureReason`, is a row of the client's error ladder, a
`MountayaException`, which the unit's barrel publishes on every platform and the client's leaves
out (§7).

- A secret not opening with `whsk_`, which the refusal never quotes, and a negative tolerance are
  `ConfigurationException`s before the header is read. A `Duration` and a `DateTime` hold no
  infinity, so the native SDKs' refusal of a tolerance or a clock that is not finite has no Dart
  value to refuse.
- Then the header is read, then the signature, then the time: a header missing or white space alone
  (`missing-header`), one that is no `t=<seconds>,v1=<signature>` (`malformed-header`), a signature
  no `v1` equals (`signature`) and a `t` further from the time than the tolerance (`timestamp`) are
  each a `WebhookSignatureException` of that `reason`, in that order; a distance equal to the
  tolerance is accepted. The header's edges no case reaches are answered as `CONTRACT-GAPS.md`
  records.
- The signature is HMAC-SHA256 from `package:crypto`, keyed by the whole secret's UTF-8 bytes,
  `whsk_` included, over `<t as written>.` and the body's bytes, in lowercase hexadecimal, and every
  `v1` is compared with it byte for byte reading every byte, so the time taken says neither how much
  of a forged signature was right nor which secret of a rotation signed.
- A body that verifies is decoded as the printed typed event (§3), its instants `DateTime`s. An
  event this build cannot type is `unknown`, holding the envelope, so a receiver still acknowledges
  it and deduplicates it by its `id`. Only a body that holds no envelope at all is a
  `ConfigurationException` carrying the decoder's failure, with no reason of a signature's
  (`transport.webhooks.verify-signature`).

**A large answer is decoded off the UI isolate.** Both native SDKs decode away from the thread a
screen draws on, and in Flutter that thread is the UI isolate, where a multi-megabyte GeoJSON body
decoded in place costs frames. Every body is decoded once, by `utf8.decoder.fuse(json.decoder)`,
which skips the intermediate string, and a body larger than a threshold the client is configured
with, 256 KiB unless it names another, is decoded and built into its type by `Isolate.run`, whose
result returns without a copy. A failure there is the decode's failure, the base `ApiException`
carrying it as its `cause`. The body goes there as a `TransferableTypedData` built from the chunks
the network handed over, which is its one copy: it is never joined into one list on the way, and
the transfer copies nothing, where a `Uint8List` the closure captured would be copied into the new
isolate's message. A Data API answer to a digest is decoded once like any other, its refusal read
from the envelope that one decode answers, so a large one is never decoded on the calling isolate
first. The threshold applies on the VM too, where a server's isolate is the one serving its other
requests. 256 KiB is what was measured to keep the calling isolate's cost of a body under a frame's
share: decoding a GeoJSON body there took about 0.6 ms at 128 KiB and 1.3 to 1.4 ms at 256 KiB on the
ahead-of-time code of an arm64 Mac, where handing it off cost the calling isolate under 0.1 ms but
the whole decode took about as long at that size, and twice as long past 384 KiB, spawning and
filling an isolate of its own (`tool/benchmark.dart --only decode`). No size under the threshold
cost the calling isolate 4 ms, so it stays where it is. Each large body has an isolate of its own rather than one kept alive: a kept isolate
answers by `SendPort.send`, which copies the decoded value, decodes one body at a time, and
measured no faster over a run of large bodies. The decoder goes with the body, so every reader the
transport sends to that isolate, a page's included, is built in a function of its own from the
decoders alone and captures nothing of the transport, and a decoder a caller hands `send`, `walk`
or `query` may capture nothing an isolate cannot be sent, as their documentation says.

**One type reaches the network.** The transport is written against `package:http`'s `Client`, at the
release that added abortable requests, and sends every body as bytes, a JSON body written straight
into its UTF-8 by `JsonUtf8Encoder`: the bytes `utf8.encode(jsonEncode(json))` gives, with no string
of the whole body between. A client handed no `Client` sends through the one every such client of
its isolate shares, an `IOClient` over `dart:io`'s `HttpClient`, on both devices and on the VM, as
`sdk-swift` and `sdk-kotlin` share one session to a process. It is made with the first such client
and keeps a connection two minutes after its last request, where `dart:io` keeps one 15 seconds and
OkHttp five minutes: a reroute asked for minutes after the last request, on the weak signal that so
often asks for one, finds its connection open rather than pay a new TCP and TLS handshake, and two
clients reach one origin over one connection, which a test against a server on the loopback holds.
Each client holds it while it is open, and `close()` lets go of that hold alone, so closing one
leaves every other sending; the last hold let go closes it. That last close is deliberate:
`dart:io` keeps an isolate running for as long as its client keeps a connection, so a command-line
tool that closed its last client would otherwise stay up two minutes after its work, where it ends
at once, as it did when each client closed its own; the next client made makes another.
`IOClient` is Dart's own HTTP/1.1 stack over
BoringSSL, which reads neither the system's proxy nor a user's certificate authorities; an app that
wants the operating system's stack hands the client `CupertinoClient` on iOS or `CronetClient` on
Android, and every guarantee above is set by the transport on each request, so it holds under
either. Every header name and value the transport writes is one each of them carries, a name of
RFC 9110's token characters and a value of printable ASCII, U+0020 to U+007E: `dart:io`'s
`HttpHeaders` throws a `FormatException` on any character past U+007F as `IOClient` writes the
request, which `IOClient` does not wrap and which would read as a request that never arrived and be
repeated, and another client would send such a value in an encoding of its own, which is why the
contract holds every SDK to printable ASCII (`sdk/SPEC.md` §1 and §13). So a value
outside it is refused with `ConfigurationException` before any request, and never repeated: a
credential member and the language as the client is made, a caller's header, an `If-Match`, an
`Idempotency-Key` and a form part's media type as the call is prepared, the last since a line break
in it would write a header or a whole part of its caller's choosing, and a session token read per
request, a visitor's `Cookie` and the position a stream resumes from as each attempt is written,
the `Cookie` a map's request carries included, as `mapRequestHeaders` reads it.
The conformance suite runs on `IOClient`. `package:http` and `dart:io`'s `HttpClient` appear
in the transport and nowhere else, and the transport's `Client` is the seam a test substitutes to
run the retry, credential and error fixtures without a server; a consumer's test does the same with
`package:http`'s `MockClient`, its streaming form for an event stream. §7 holds the rule.

## 5. The naming law

`sdk/SPEC.md` §9, in Dart and Flutter.

| Rule | Spelling here |
| --- | --- |
| `<Subject><Widget>` | governs the Flutter packages. The widget's last token is what it is on screen, and its subject is the domain entity its arguments ACCEPT, not what it emits: `ItineraryProfile`, `ItinerarySegmentTable`, `WaypointCard`. A widget whose arguments name no entity takes no subject: `MapView`, `MapControls`, `ZoomControl`. |
| One subject, one spelling | an accessor a Flutter package publishes over its own `InheritedWidget` leads with the package's subject, `MountayaScope.of(context)`, the scope both native SDKs name `MountayaScope` and `mountayaScope`, and the same subject never appears under two spellings across the packages. No accessor reads a client: nothing below the app holds one (§8). |
| Noun-symmetric controlled pair | a value `x` pairs with a handler `onXChanged`, matched on TYPE as well as name: a value may widen by a nullability the widget never emits, and may not be a different type wearing the same word. |
| Closed handler verbs | `onChanged` `onClosed` `onDestroy` `onError` `onHover` `onReady` `onSelected` `onTap` `onToggled`, plus compounds built from them (`onCameraChanged`, `onGroupToggled`). A synonym of one already in the set is refused; a domain verb naming an action (`onMerge`) is fine. |
| `Engine` for a machine | `SessionTokenEngine`, `SearchEngine`, `NavigationEngine`, `MapEngine`. A machine is what the layout law files under `engines` (§6), and a type there never ends in Controller, Manager, Session, Service or Coordinator, which all mean Engine. `Controller` is the one worth saying in Flutter, whose own idiom invites it; `maplibre_gl`'s `MapLibreMapController` is that package's name, not ours. Outside `engines` the words are the domain's: a value describing an edit in progress may be an edit session. |
| `inert` for a null object | `InertLocationSource`, `InertGeolocation`, `InertNavigationVoice`. The other words for it are refused as the first whole word of a name: null, noop, nop, dummy, never, silent and a bare no, so `NullableValue` passes and `NoopClock` does not. `memory` does NOT mean `inert`: an implementation that keeps values for its own lifetime is a memory implementation that forgets, which is a different promise from a seam that does nothing. |
| A type says what it is | it never ends in Helper or Util, singular or plural: those name what its author could not. |

**The handler verbs are Flutter's idiom of the contract's set.** Flutter writes a callback in the
past tense where it reports what happened (`onChanged`, `onSelected`) and names a gesture by what a
finger does (`onTap`), and the set follows it. `onClick`, as the DOM and Compose say, and
`onPressed`, as Material's buttons say, are refused as synonyms of `onTap`: this SDK brings no
Material, and a touch surface is tapped. The contract leaves the idiom to each ecosystem and holds
the set closed in every one, so the words differ between the SDKs while the set is one, and a
reader moving between them reads this table:

| `sdk-swift` | `sdk-kotlin` | `sdk-dart` |
| --- | --- | --- |
| `onChange` | `onChange` | `onChanged` |
| `onClose` | `onClose` | `onClosed` |
| `onSelect` | `onSelect` | `onSelected` |
| `onToggle` | `onToggle` | `onToggled` |
| `onTap` | `onClick` | `onTap` |
| `onHover`, `onError`, `onReady`, `onDestroy` | the same | the same |
| `onCameraChange` | `onCameraChange` | `onCameraChanged` |
| `window`, a `Binding` | `window`, a `MutableState` | `window` and `onWindowChanged` |
| `preferences`, a `Binding` | `preferences` and `onPreferencesChange` | `preferences` and `onPreferencesChanged` |
| `picked`, a `Binding` | `picked`, a `MutableState` | `picked` and `onPickedChanged` |
| `query` and `isConfined`, each a `Binding` | `query` and `isConfined`, each a `MutableState` | `query` and `onQueryChanged`, `isConfined` and `onIsConfinedChanged` |
| `onToggleGroup`, `onToggleAll` | the same | `onGroupToggled`, `onAllToggled` |
| `onZoomInTap`, `onZoomOutTap`, `onWaypointTap`, `onSegmentTap`, `onLockedTap` | `onZoomInClick`, `onZoomOutClick`, `onWaypointClick`, `onSegmentClick`, `onLockedClick` | `onZoomInTap`, `onZoomOutTap`, `onWaypointTap`, `onSegmentTap`, `onLockedTap` |

A compound puts the thing first and the verb last, as Flutter's own do (`onGroupToggled`, as
`onExpansionChanged`), where the siblings put the verb first. What a data element points at is
`onHover` in all three, the profile's sample and a table's row alike, each handed in place of the
map's writes. A value the siblings hold as a binding is a controlled pair here, so the waypoint
table's `picked`, the services picked, pairs with `onPickedChanged`: `Picked` names the value and
`Changed` the event, and the naming gate lets that one name through with its sentence, since it
reads `Picked` as a synonym of `Selected` everywhere else.

**The kind an exception carries is `<Owner>Kind`.** `sdk-swift` and `sdk-kotlin` nest a `Kind` in
the error that carries it, `LocationError.Kind` and `LocationException.Kind`; Dart nests no type, so
it flattens the one word onto its owner's name, an open extension type over the kind's text beside
the exception: `LocationExceptionKind` for `LocationException`, `SpeechExceptionKind` for
`SpeechException`, and `MapExceptionKind` for `MapException`, the natives' `MapError.Kind` and
`MapException.Kind`, which wraps the kind's name rather than its contract id, since five kinds share
`not-found`, and reads that id as `id` (§8). Each kind's member is spelled as the natives spell
theirs, so a reader moving between the SDKs finds `LocationExceptionKind.audioUndeclared` where
Swift writes `LocationError.Kind.audioUndeclared`.

**A published widget never shadows a name Flutter's widgets library publishes.** A consumer imports
`package:flutter/widgets.dart` beside this SDK in every file that uses it, and a shadowed name makes
the framework's own class ambiguous there.

**Refused by name, and what stands instead:**

| Refused | Because | Instead |
| --- | --- | --- |
| `MountayaNavigationScreen` | a prefix the package already says; fuses the engine with a screen | `NavigationEngine`, rendered by `MapView` |
| `ElevationProfileWidget` | `Widget` is the class every widget extends, not what it is on screen; its input is an itinerary, so that is its subject | `ItineraryProfile` |
| `MountayaRoutePresentation` | a prefix; a route is data the map draws, not a widget | `MapView`, drawing the route |
| `MapEditController` | `Controller` means `Engine` | an edit engine under `engines` |

**The entity vocabulary** is the set of types `mountaya_client` and `mountaya_geo` publish. A name
claiming a subject outside it fails the gate.

**The law reads every hand-written name another library can name**, published or not, since an
unexported name is one `export` away from being published and a contributor reads the same
vocabulary a consumer does. A library-private name, which leads with `_`, is one no other library
can name, so the law does not read it. The component, accessor, controlled-pair and handler rules
are the exception: they describe what a consumer is handed and read the public libraries only. This
is `sdk/SPEC.md` §9, held the same way by every SDK's gate.

**The law stops at the generated boundary.** Generated names are the contract's (§3), and Pigeon's
are the channel's, and the gate reads neither.

**An enum member is the one generated name the contract's casing law reaches.** `sdk/SPEC.md` §9
reads a member's words off its contract name and leaves each language to case them as it cases a
member, so the printer writes them in lowerCamelCase, as this law writes a constant, and a reserved
word with a trailing `_`, as `dart:io` writes `HttpStatus.continue_` (§3): a consumer reads
`TileLayerType.line` and `ActivitySlug.hikingAndTrail` beside its own constants, where the names
the contract gives whole read `TileLayerType.TileLayerTypeLine` and
`ActivitySlug.HIKING_AND_TRAIL`, the `SCREAMING_CASE` the casing below refuses. The same section
has `sdk-swift` write the same words in lowerCamelCase and `sdk-kotlin` in UpperCamelCase
(`TileLayerType.Line`), each its language's casing of a member, so a consumer moving between them
finds one word under each idiom. The words are the contract's and the printer's alone, so the gate
reads them no more than the rest. A hand-written member whose word Dart reserves takes the same
trailing `_`, `NavigationInstructionKey.continue_` beside the printed `ManeuverType.continue_`, so one
word reads alike on both, and the gate lets that one name through with its sentence.

**Dart's own guidelines, where Mountaya is stricter.** Casing is Effective Dart's: types
`UpperCamelCase`, members and constants `lowerCamelCase`, never `SCREAMING_CASE`, and an acronym
longer than two letters is a word (`HttpClient`, `PoiPanel`, `loadHttpUrl`). A rule's name is a
bare noun or verb phrase, `poiPanelRows`, `searchListState`, `segmentRowCell`, as `sdk-kotlin`
names them, where `sdk-swift` adds `Of`. A widget's constructor takes `super.key` first, its
`required` arguments next and `child` or `children` last, as Flutter's own widgets are written, and
a constructor is `const` wherever its arguments allow one, because a non-const widget in a list
rebuilds its whole subtree on a parent rebuild and a route list is exactly where that costs a frame.
A published value of two fields or more takes them as named parameters, `required` where it requires
them and `const` where they allow it, `ProfileRange(from:, to:)` and `CursorMarkerPin(color:,
glyph:)`, because two positional fields of one type, a range's bounds or a pin's colour and glyph,
swap with no message, and a field added later is a break of every call site; one argument that says
what the value is stays positional, an exception's first, `MapException(kind, name:)` as
`ApiException(status)`, and the source a second form reads, `MapLayer.fromTile(layer, source:)`, and
a value of one field may take it positionally, `GeoJsonPoint(coordinates)`. No other first field
stays positional, however much it names the value: `Credential.publishable(key:)`,
`HexColor(hex:)`, `ProfilePlace(placement:)`, `ReadoutBand(measure:)`,
`ReadoutInstantRow(moment:)`, `SearchSnapshot(query:)` and a search payload's id or point are named
as the rest are. A case of a family Dart writes as one class takes its one value positionally, as a
value of one field does, `ItineraryStroke.line(color)`, and names its values where it carries two,
`DrawingPaint.token(token:, opacity:)`.
The rest, no `!`, no `late` on a mutable field, no logging and a domain type over a bare `String`,
is the Dart conventions' and is not restated here.

**Two names are exempt, each with its sentence.** `MountayaException` is the one prefixed type: a
bare `Exception` would shadow `dart:core`'s in every file that imports this SDK. `onResponse`, the
client's hook told of every answer (§4), names no widget's event and is outside the handler set, as
`sdk-kotlin` records it. The admin unit's extension needs no exemption: it is `ClientAdmin`, named
as the core's extensions on the client are, `ClientMapReads` and `ClientUnitReads`, since a consumer
names it only to `show` or `hide` it and the call it enables reads `mountaya.admin` whatever it is
called, where both native SDKs' are unnamed.

**One word for one concept.** Where the three SDKs spelled one concept apart, the word is the one
most of them wrote, and where no word had a majority it is the contract's (`sdk/SPEC.md` §6, §9).
The form stays each language's, which the table of kept differences below records:

| Concept | Word | `sdk-dart` | `sdk-swift` | `sdk-kotlin` |
| --- | --- | --- | --- | --- |
| An engine's states, a session's snapshots, a seam's standings, as a stream | `subscribe` | `subscribe()`, a broadcast `Stream`, beside the `state` or `snapshot` read | `subscribe()`, an `AsyncStream` | the `StateFlow` that is the read and the stream in one: `state`, `snapshot`, `standing` |
| A Data API operation's declaration, and the field tree a query narrows | `DataOperation`, `selection` | `DataOperation(…, selection:)` | `DataOperation(name:inputType:selection:timeout:)` | `DataOperation(…, selection)` |
| Filling a URL template | `filled` | `UrlTemplate.filled(values)` | `URLTemplate.filled(with:)` | `UrlTemplate.filled(values)` |
| The admin unit, and a call into it | the contract's table ("The three layers, in every language") | package `mountaya_admin`; `mountaya.admin.<resource>.<operationId>(…)` through `extension ClientAdmin on Mountaya` | product and target `MountayaAdmin`; `mountaya.admin.…` | module `mountaya-admin`, package `com.mountaya.admin`; `mountaya.admin.…` |
| The admin unit's types | `AdminSchema` | `package:mountaya_admin/admin_schema.dart`, under the prefix `admin_schema`, beside the core's `rest_schema` | `AdminSchema` | `AdminSchema` |
| The three credentials | the variant and `Credential` | `PublishableCredential`, `SecretCredential`, `ShareCredential` | `Credential.publishable`, `.secret`, `.share` | `Credential.Publishable`, `.Secret`, `.Share` |
| A credential built from its parts | no word | `Credential(publishableKey:, sessionToken:, shareToken:)` | `Credential(publishableKey:sessionToken:shareToken:)` | `Credential(publishableKey, sessionToken, shareToken)` |
| RFC 7946's geometries | `GeoJson…` | `GeoJsonGeometry`, `GeoJsonPoint`, … `GeoJsonGeometryCollection` | `GeoJSONGeometry`, … | `GeoJsonGeometry`, … |
| A walk's default and largest page | on `PageWalk` | `PageWalk.defaultPageSize`, `PageWalk.maxPageSize` | the same | the same |
| A webhook event's data and the attributes its change moved | `PayloadData`, `previous_attributes` | `WebhookEventPayloadData.previous_attributes` | `WebhookEvent.PayloadData.previous_attributes` | the same |
| A zoom window a camera refuses | `zoomBoundsRefused` | `MapExceptionKind.zoomBoundsRefused` | `MapError.Kind.zoomBoundsRefused` | `MapException.Kind.ZoomBoundsRefused` |
| A map's events | `tap`, `longTap`, `featureTap`, `featureHover`, `failure`, `layersChange`, `accessRefused`, `accessRestored` | `MapEventTap`, `MapEventLongTap`, `MapEventFeatureTap`, `MapEventFeatureHover`, `MapEventFailure`, `MapEventLayersChange`, `MapEventAccessRefused`, `MapEventAccessRestored` | `MapEvent.tap(_:)`, … | `MapEvent.Click`, … |
| A map source's kind | `kind`, `geoJson` | `MapSource.kind`, `MapSourceKind.geoJson` | `MapSource.kind`, `.geoJson(_:)` | `MapSource.kind`, `MapSource.Kind.GeoJson` |
| The elements' scope | `MountayaScope` | `MountayaScope(statement:, tokens:, scheme:, child:)`, `MountayaScope.of` | `.mountayaScope(_:)` | `MountayaScope(statement, scheme, content)` |
| A long press on the map | `longTap` | `ScriptedMapSurface.longTap` | `ScriptedMapSurface.longTap(at:position:)` | `ScriptedMapSurface.longClick` |
| An instant written as a date, a time of day or both, and their lengths | `formatDateTime`, `DateLength`, `TimeLength` | `formatDateTime(instant, locale, timeZone, dateLength:, timeLength:)` | `formatDateTime(_:locale:timeZone:dateLength:timeLength:)` | `formatDateTime(instant, locale, timeZone, dateLength, timeLength)` |

The three wrote `formatDate` until the contract's registry 15, and moved together to the contract's
word: the formatter writes a time of day alone, which a date's name would hide, and `dateTime` is
the word the fixture's `kind` and `sdk-typescript`'s `dateTimeFormat` already spoke. Dart's
`prepareFormatDateTime`, which neither native SDK needs, moved with it.

**Kept differences.** What differs between the SDKs on purpose, each for the reason beside it; a
difference this table does not hold is a defect in one of them. The table is the same, row for row
and cell for cell, in `sdk-swift`'s and `sdk-kotlin`'s SPEC.md, so a change to one is made in all
three:

| Concept | Dart | Kotlin | Swift | Why kept |
| --- | --- | --- | --- | --- |
| Member casing | lowerCamelCase: `cursorMarkerGlyph`, `searchLimitMax`, `schemaVersion`, `TileLayerType.line` | UpperCamelCase for an enum's and an open vocabulary's members, `MapException.Kind.LayerNotFound`, `LayerRank.Chrome`; SCREAMING_SNAKE_CASE for a top-level `const val`, `CURSOR_MARKER_GLYPH`, `SEARCH_LIMIT_MAX`, `SCHEMA_VERSION`, `MODEL_DIGEST` | lowerCamelCase: `cursorMarkerGlyph`, `searchLimitMax`, `schemaVersion` | each language's casing |
| Acronyms | words: `Url`, `UrlTemplate`, `PoiPanel`, `PoiStyle`, `GeoJsonPoint` | words: `Url`, `UrlTemplate`, `HttpExchange`, `PoiPanel`, `GeoJsonPoint` | capitals in a type, `URI`, `URLTemplate`, `APIError`, `BaseURLs`, `HTTPExchange`, `JSONValue`, `POIPanel`, `POIStyle`, `GeoJSONPoint`, and a word in a member, `baseUrls`, `requestId` | each language's acronym rule, Swift's set by the kind of declaration |
| A tap | `onTap`, `onZoomInTap`, `MapEventTap`, `longTap` | `onClick`, `onZoomInClick`, `MapEvent.Click`, `MapEvent.FeatureClick`, `MapEvent.LongClick`, `ScriptedMapSurface.longClick` | `onTap`, `onZoomInTap`, `MapEvent.tap(_:)`, `longTap` | each platform's word for a finger on a screen |
| A failure's type | `…Exception`: `ApiException`, `MapException` | `…Exception`: `ApiException`, `MapException` | `…Error`: `APIError`, `MapError`, `SearchBranchError` | each language's word for what is thrown, which `sdk/SPEC.md` §3 allows |
| A name the standard library holds | `QueriedFeature.id`, an `Object?` | `QueriedFeature.Id.Text`, since a nested `String` would shadow `kotlin.String` inside `Id` | `QueriedFeature.ID.string(_:)` | read as a reserved word |
| Argument labels | `featuresAt(point)`, `haversineMeters(a, b)` | `featuresAt`, `haversineMeters` | `features(at:)`, `haversineMeters(from:to:)`, `Glyph(_:in:)`, `layerIds(forKey:)` | Swift's labels, which the registry records |
| A constructor that may refuse | `SearchLimit.of`, `SearchPause.of`, `GlyphSet.of` | `SearchLimit.of`, `SearchPause.of`, `GlyphSet.of` | `init?(_:)`, `init?(name:…)`, `init?(chaining:)` | Swift's failable `init?` |
| A second form of a call | a name of its own: `PixelPadding.all`, `ProfilePlace.of`, `MapLayer.fromTile`, `MapSource.fromTile`, `roadAccessKindOfDataApi`, `addDirectionsResult` | overloads | overloads: `init(_:)`, `addDirections(_:fit:)` over an input or a result | Dart has no overloading |
| A position along a followed route | `positionAtMetersRoute(route, meters)`, beside `positionAtMeters(line, meters)` | `positionAtMeters(route, meters)`, overloaded on a `FollowedRoute` | `positionAtMeters(_:meters:)`, overloaded on a `FollowedRoute` | Dart has no overloading, so the second input takes the input's word, `Route` |
| The layers panel's time and pictures, through the stack | `MapControls(offersTime:, thumbnail:)` | `MapControls(…, offersTime, thumbnail)` | `MapControls(_:…offersTime:thumbnail:)` | the three take each as an argument of the stack's own, where `sdk-typescript`'s `MapControls` takes them in its `layersPanel` props bag, React's way of handing a child its props |
| An instant written with neither length named | `formatDateTime(instant, locale, timeZone)` writes the long date, `DateLength.long` | `formatDateTime(instant, locale, timeZone)` writes the long date, `DateLength.Long` | `formatDateTime(_:locale:timeZone:)` writes the long date, `DateLength.long` | every case of `geo.format.locale-services` names a length, so the three keep the default `formatDate` wrote, where `sdk-typescript`'s `dateTimeFormat` handed no style writes ECMA-402's numeric date, `Intl.DateTimeFormat`'s own default |
| The error ladder | a class per row, `ApiException.of`, `IdempotentAnswerUnavailableException.answer`, `MapException.reason` | a class per row, `ApiException.of`, `IdempotentAnswerUnavailableException.answer`, `MapException.reason` | one `APIError` with a `Kind` per row, `APIError.IdempotentAnswer`, `APIError.unavailableAnswer`, `MountayaError.api(_:)`; `MapError.Kind.fixRefused(_:)` carrying its reason | Swift writes one error type for each family |
| A kind | top-level: an exception's `MapExceptionKind`, `LocationExceptionKind` and `SpeechExceptionKind`, and `WebhookSignatureReason`, `ActingUser`, `CameraMotionKind`, `ItineraryStrokeKind`, `SearchLabelKind`, `MapSourceKind` | nested `Kind`, `Reason`, `ActingUser` | nested `Kind`, `Reason`, `ActingUser` | Dart nests no type, so an exception's kind writes its owner before `Kind`, as the natives' words read, and every other keeps its spelling |
| A nested type | top-level, the owner's words and the variant's in one name: `MapEventFailure`, `FunctionSessionToken`, `MultipartFile`, `ItineraryResourceIdle` | nested classes: `MapEvent.Failure`, `SessionToken.Function`, `MultipartPart.File`, `ItineraryResource.Idle` | nested cases: `MapEvent.failure(url:status:cause:)`, `SessionToken.function(_:)`, `MultipartPart.Content.file(_:filename:contentType:)`, `ItineraryResource.idle` | Dart nests no type; `sdk-dart`'s §5 lists every one it writes at the top level |
| A wire spelling's reader | `id` (an enum's that has one, and `MapExceptionKind`'s, which wraps its `name`), `value` (an open vocabulary's, `WebhookSignatureReason`, `LocationExceptionKind` and `SpeechExceptionKind` among them), `name` (`MapPanel`) | `id` (an enum's, `BadgeSurface`, `GeolocationPermission` and `ThemeScheme` among them), `value` (an open vocabulary's), `name` (`MapPanel`) | `rawValue` | Swift's `RawRepresentable` |
| A set of options | `Set<ProfilePart>`, `ProfilePart.standard` | `Set<ProfilePart>`, `ProfilePart.standard` | `ProfileParts`, an `OptionSet`, `.standard` | Swift's `OptionSet` |
| A span spanned again | `ProfileSpan.spanning(from, to)` | `ProfileSpan.spanning(from, to)` | settable `from` and `to` | Swift changes a copy |
| An engine observed | `state` and `subscribe()` | one `StateFlow`, an engine's `state`, the session's `snapshot` and `DeviceLocationSource.standing` | `state` and `subscribe()`, a seam `@Observable` | Kotlin's `StateFlow` is the read and the stream at once |
| A stream read | `listen` | `collect` | `makeAsyncIterator` | each language's |
| A value copied | `copyWith` | `copy`, and a `Builder`: `MapPaint.Builder`, `FieldSelection.Builder` | `var` and a change | each language's |
| A function handed in | a `typedef` | a `fun interface`, `SearchFetch`, `NavigationRouteSource`, `ItinerarySource`, or a function type a `typealias` names, `CookieSource` | a `typealias`: `SessionTokenEngine.Mint`, `CookieSource` | each language's |
| A location source over a stream | `LocationSource.fromStream` | `FlowLocationSource` | `StreamLocationSource` | each platform's stream |
| The HTTP seam | `httpClient:`, package:http's `Client` | `exchange`, `HttpExchange`, and `MapView(okHttpClient)` | `exchange:`, `HTTPExchange`, `SystemExchange` | each ecosystem's client |
| Time and chance | a zone's `Timer`, `random:` | `clock`, `random`, `dispatcher`, `scope`, `timeSource` | `clock:`, `wallClock:`, `sleep:`, `random:` | each SDK's seams |
| Cancellation | `AbortSignal`, `AbortedException`, `RequestOptions.signal` | a coroutine's | a task's | each language's |
| A cause's stack trace | `MountayaException.causeStackTrace` | none, a `Throwable`'s own | none | a Dart exception carries none |
| A client closed | `Mountaya.close()` | `Mountaya.close()` | none, a client freed with its last reference | Swift counts references |
| A JSON value | `Object?` | `JsonElement` | `JSONValue` | each language's |
| A page's metadata | the printed `ListMetadata` | `RestSchema.ListMetadata` | `PageMetadata`, a protocol | Swift's generic constraint |
| A paged query | `PagedQuery`, each printed `Get…Query` | `PagedParameters`, each printed `…Parameters` builder | `PagedQuery`, each printed `Get…Query` | each printer's structure: Kotlin's builds every operation's parameters in one builder |
| A form's parts | `MultipartBody(fields:, files:)`, `MultipartFile` | `List<MultipartPart>` | `[MultipartPart]` | package:http's `MultipartRequest` |
| A JSON error's path | `List<Object>?`, each a `String` or an `int` | `List<ErrorEntry.PathComponent>` | `[ErrorEntry.PathComponent]` | JSON's own key and index |
| A matched range | `HighlightRange` | `IntRange` | `Range<String.Index>` | Dart has no range type |
| A layer's patch | `MapPatch` | a map | `[String: JSONValue?]` | Dart has no undefined |
| An operation called by its declaration | `send(…, pathParameters:, query:, decodeData:, decodeMetadata:)`, its facts on `OperationDeclaration` | `send(operation, path, data: KSerializer, metadata, query: List<Pair>…)`, the printed `OperationTable` | `send(_:path:query:…)` over `Decodable`, the printed `OperationFacts` | each SDK's decoding and printed facts |
| A seam with no class of its own | `Geolocation.fromFunctions` | `object :` | a struct | Dart has no anonymous class |
| The UI framework's binding | `asValueListenable()`, on an `Engine<S>` and on a `NavigationEngine` | none | none | Flutter's `ValueListenable` |
| A scope stated | `MountayaScope(statement:, tokens:, scheme:, child:)`, `MountayaScope.of` | `MountayaScope(statement, scheme, content)`, `LocalMountayaScope`, `LocalMountayaTokens`, `themeSchemeInForce()` | `.mountayaScope(_:)`, `.mountayaTokens(_:)`, `\.mountayaScope` | each framework's accessor |
| A view's children | `child`, `children` | `content` | `content:`, a `@ViewBuilder` | each framework's |
| A view disabled | `enabled:` | `enabled` | `.disabled(_:)` | SwiftUI's modifier |
| A platform's arguments | none | `modifier`, `scope`, `Context` | none | Compose and Android |
| One SDK's arguments | `photoBuilder`, `onLinkTap`, `requestRules` with `MapRequestRule`, `queryFeaturesAt` | `photo`, `transformRequest` with `MapRequest` | `photo:`, `transformRequest` with `MapRequest` | Flutter's idiom |
| A handler's tense | `onChanged`, `onSelected`, `onToggled`, `onCameraChanged`, `onGroupToggled` | `onChange`, `onSelect`, `onToggle`, `onCameraChange`, `onToggleGroup` | `onChange`, `onSelect`, `onToggle`, `onCameraChange`, `onToggleGroup` | `sdk/SPEC.md` §9 holds the set closed and leaves each SDK its tense |
| A value a view and the app share | the value and `onXChanged`: `window`, `picked`, `query`, `isConfined` | a `MutableState`: `window`, `picked`, `query`, `isConfined` | a `Binding`: `window`, `picked`, `query`, `isConfined` | each framework's |
| A map view's plumbing | none | `ComposableSingletons` | `MapView.Coordinator`, `makeUIView(context:)` | each framework's |
| A position refused | `ConfigurationException` | `ConfigurationException` | `PositionError`, which `setPosition(_:)` throws | Swift's typed throw |
| A device source closed | `DeviceLocationSource.close()` | none | none | a Dart stream must end |
| A double's refusal | `ScriptedAnswerError` | `IllegalStateException`, from `check` | `ScriptedAnswerError` | Kotlin's `check` |
| A voice readied ahead of its first sentence | `SpeechNavigationVoice.prepare()`, a `Future<void>` that completes once the platform reports whether the engine started | `SpeechNavigationVoice.prepare()`, a `suspend fun` that returns once the platform reports whether the engine started | `SpeechNavigationVoice.prepare()`, `async`, which returns once the voice of the host's language is found or known to be missing | one name, each language's wait, so the first maneuver is never held while the platform readies its speech, and an app learns before it what its voice holds, `engineUnavailable` among it where an engine can fail to start; `sdk-typescript` ships no voice |
| The reserved word `continue` | `continue_`: `NavigationInstructionKey.continue_`, `ManeuverType.continue_`, as `dart:io` writes `HttpStatus.continue_` | `Continue`: `NavigationInstructionKey.Continue`, `RestSchema.ManeuverType.Continue`, which a member's UpperCamelCase keeps clear of the keyword | `` `continue` ``: `NavigationInstructionKey.continue`, `RestSchema.ManeuverType.continue`, escaped where it is declared and read as `.continue` | each language reserves it and writes the word itself where its grammar lets it; `sdk-typescript` writes the wire's string, `"continue"` |
| Where a large body is decoded | off the caller's isolate above a size the client takes, `decodeOffIsolateAbove`, 256 KiB unless another is passed | off the caller's thread, on the client's `dispatcher`, `Dispatchers.Default` unless another is passed, every body alike, with no option | off the caller's actor, in the transport's own asynchronous work, with no option | a Dart isolate shares no memory, so moving a body costs a copy only a large one repays |
| The secret credential | `SecretCredential(key)`, on the Dart VM alone, and `Credential(…)` from parts takes no secret key | `Credential.Secret(key)`, and `Credential(…, secretKey = …)` from parts, both on the jvm alone | `.secret(key:)`, and `Credential(secretKey:publishableKey:sessionToken:shareToken:)` from parts, unavailable on every app platform | each language's form of a credential's case, refused in an app at compile time where the language can, as `sdk-typescript`'s browser build refuses `{ secretKey }` |
| A previous value stated or absent | the value, and `moved`, the set of the fields the change moved, which tells a null held from a field not moved | `Stated<T>?`: null where the field did not move, a `Stated` holding null where it held null | `T??`: `nil` where the field did not move, `.some(nil)` where it held null | each language's way to tell absent from null; `sdk-typescript` leaves the key out where the field did not move |
| A webhook event's variant | a class per type, `<Type>Event`: `CollectionDeletedEvent`, `OrganizationMemberUpdatedEvent` | a class per type nested in `WebhookEvent`: `WebhookEvent.CollectionDeleted`, `WebhookEvent.OrganizationMemberUpdated` | a case per type of the `WebhookEvent` enum, `.collectionDeleted(_:)`, carrying a `WebhookEvent.Payload` | Dart nests no type, so it writes the type before `Event`; Swift's `switch` reads an enum's cases; `sdk-typescript` narrows one union by its `type` |
| A data element over an engine or an id | named constructors: `ItineraryProfile(cache:, itineraryId:)` and `ItineraryProfile.engine(engine:)`, the same for the two tables | overloads: `ItineraryProfile(itineraryId, cache, …)` and `ItineraryProfile(engine, …)`, the same for the two tables | overloads: `ItineraryProfile(itineraryId:cache:…)` and `ItineraryProfile(engine:…)`, the same for the two tables | Dart has no overloading; `sdk-typescript`'s `<ItineraryProfile itineraryId>` reads through the provider's client alone |
| What a map tells | a method, `MapEngine.events()`, a `Stream<MapEvent>` | a method, `MapEngine.events()`, a `Flow<MapEvent>` | a method, `MapEngine.events()`, an `AsyncStream<MapEvent>` | one name, each language's stream: a method, since each call hands a listener a stream of its own, as `subscribe()` does; `sdk-typescript`'s map tells by MapLibre's `on(type, listener)` |

**Dart flattens a nested type, and keeps the native SDKs' word.** Dart nests no type, so a type the
native SDKs nest under its owner is a top-level type here, its words the natives', in one of four
arrangements: `<Owner><Variant>`, the most common; `<Variant><Owner>` (`…SessionToken`,
`…NavigationError`, `…Credential`); a shortened owner (`Search…`, `Plot…`, `Scripted…`,
`Geolocation…`, `…Body`); and a dropped owner (`DrawingPaint`, `PaintedShape`, `FillRule`,
`LineCap`, `LineJoin`, `ItineraryPaint`, `SegmentPaint`). Each keeps its spelling:

| Dart | Swift / Kotlin |
| --- | --- |
| `ActingUser` | `CredentialDeclaration.ActingUser` |
| `IdempotentAnswer` | `APIError.IdempotentAnswer` (S) / `IdempotentAnswer` (K) |
| `FunctionSessionToken`, `MintedSessionToken`, `SourceSessionToken`, `ValueSessionToken` | `SessionToken.function(_:)`… / `SessionToken.Function`… |
| `JsonBody`, `MultipartBody`, `MultipartFile` | `RequestBody.json(_:)`, `.multipart(_:)`, `MultipartPart.Content.file` / `RequestBody.Json`, `.Multipart`, `MultipartPart.File` |
| `WebhookSignatureReason` | `WebhookSignatureError.Reason` / `WebhookSignatureException.Reason` |
| `DrawingPaint`, `PaintedShape` | `GlyphDrawing.Paint`, `GlyphDrawing.PaintedShape` |
| `GlyphSetPaint` | `GlyphSet.Paint` |
| `FillRule`, `LineCap`, `LineJoin` | `ShapePaint.FillRule`, `.LineCap`, `.LineJoin` |
| `ItineraryPaint`, `SegmentPaint` | `MapPaint.Itinerary`, `MapPaint.Segments` |
| `ItineraryResourceIdle`, `…Resolving`, `…Resolved`, `…Failed` | `ItineraryResource.idle`… / `ItineraryResource.Idle`… |
| `ItineraryStrokeKind` | `ItineraryStroke` cases / `ItineraryStroke.Casing`, `.Dashed`, `.Line` |
| `EmptyRouteNavigationError`, `RouteFailedNavigationError` | `NavigationError.Kind` (`emptyRoute`, `routeFailed(_:)`) / `NavigationError.EmptyRoute`, `.RouteFailed` |
| `PlotMove`, `PlotLine`, `PlotClose` | `PlotCommand.move(_:)`… / `PlotCommand.Move`… |
| `ProfileWaypointAtDistance`, `ProfileWaypointAtPosition` | `ProfileWaypoint.atDistance(id:distance:)`… / `ProfileWaypoint.AtDistance`… |
| `SearchQueryAsk`, `…Clear`, `…Unchanged` | `SearchQueryChange.ask(query:)`… |
| `SearchPickFit`, `SearchPickFly` | `SearchPickCamera.fit(bounds:)`, `.fly(center:zoom:)` |
| `SearchRowText`, `SearchRowMetric`, `SearchRowCount` | `SearchRowSecondary.text`, `.metric`, `.count` |
| `SearchPlacePayload`, `SearchPoiPayload`, `SearchWayPayload`, `SearchItineraryPayload`, `SearchZonePayload`, `SearchCollectionPayload` | `SearchRowPayload.place`… |
| `SearchPlaceHighlight`, `SearchPoiHighlight`, `SearchWayHighlight` | `SearchHighlight.place`, `.poi`, `.way` |
| `SearchLabelKind` | `SearchLabel` cases |
| `SegmentRowCellAltitude` … `SegmentRowCellSegment` (7) | `SegmentRowCell.altitude`… |
| `WaypointRowCellAltitude` … `WaypointRowCellWaypoint` (8) | `WaypointRowCell.altitude`… |
| `WaypointCardFactsLine`, `…MediaLink`, `…Service` | `WaypointCardFacts.Line`, `.MediaLink`, `.Service` |
| `WaypointDetailsContact`, `…Link`, `…Media`, `…Photo`, `…Property`, `…Timing` | `WaypointDetails.Contact`… |
| `GeolocationLocated`, `GeolocationRefused` | `GeolocationFix.located(position:accuracyMeters:)`, `.refused(_:)` |
| `ScriptedFrame`, `ScriptedLabel`, `ScriptedMove` | `ScriptedMapSurface.Frame`, `.Label`, `.Move` |
| `CameraMotionKind` | `CameraMotion.Kind` |
| `PublishableCredential`, `SecretCredential`, `ShareCredential` | `Credential.publishable(key:sessionToken:)`, `.secret(key:)`, `.share(token:cookies:)` / `Credential.Publishable`, `.Secret`, `.Share` |
| `WebhookEventPayloadData` | `WebhookEvent.PayloadData` |
| `LocationExceptionKind`, `SpeechExceptionKind`, `MapExceptionKind` | `LocationError.Kind`, `SpeechError.Kind`, `MapError.Kind` / `LocationException.Kind`, `SpeechException.Kind`, `MapException.Kind` |
| `MapEventTap`, `MapEventLongTap`, `MapEventFeatureTap`, `MapEventFeatureHover`, `MapEventFailure`, `MapEventLayersChange`, `MapEventAccessRefused`, `MapEventAccessRestored` | `MapEvent.tap(_:)`… / `MapEvent.Click`… |
| `MapSourceKind` | `MapSource.Kind` |

Dart also writes as one class what the natives write as cases: `StatStripCell`, `PreferenceValue`,
`LayersPanelPress`, `LayersPanelHeading`, `PreferenceLabel`, `ZoomLimit`, `CameraMotion`,
`ProfileColoring`, `WordOverrides`, `SearchListStatus`, `SearchSectionState` and `GeolocationFix`.

**The gate** is `tool/lint_naming.dart`, run as `mise run lint:naming` once at the repository root.
An exemption is keyed by name and valued by the sentence that justifies it, and the gate prints "N
checked, M exempt" so a reviewer sees the exemptions move.

**A published name is the registry's, spelled exactly.** Every `api: true` entry of the
registry's transport, geo and map layers maps `published` to one column per SDK, `typescript`,
`dart`, `swift` and `kotlin`, each the list of the declarations a consumer of that SDK calls for the
capability, spelled exactly as that SDK's API record prints them, or `scoped` where that SDK scopes
it (`sdk/SPEC.md` §9). Each SDK keeps its idiom and the registry records it, so a consumer moving
between languages finds each name where the contract says, and no gate reads one spelling as
another. The `dart` column names every declaration as `tool/api/*.txt` prints it, the error ladder
with the suffix §4 puts on it: `ApiException.status` where `sdk-typescript`'s column names
`MountayaApiError.status` and `sdk-swift`'s `APIError.status`. This SDK declares each name of its
column for every capability it does not scope, and the coverage gate (§9) reads them against the
API baselines under `tool/api/`, every public library of the five packages, the admin unit's
`tool/api/mountaya_admin.txt` beside the core's, so `constructWebhookEvent`, which the unit
declares, keeps the one spelling the registry gives it, by `==`:

- **A `Name` is a type**, a typedef among them and an extension never; a `name` is a top-level
  function, constant or variable, so a type never satisfies a function's name nor a function a
  type's; and a `Type.member` is a member the baseline prints under that type, a named constructor
  by the name after its dot, or under the type a typedef of that name stands for, since the
  baseline prints a typedef without the members of what it names.
- **A `scoped` column agrees with §11.** The gate fails a `dart` column written `scoped` for a
  capability this SDK does not scope, and one written as a list for a capability it does.
- **The conformance report lists what the baselines declare** (§9), so the contract reads what this
  SDK publishes beside what it passes, and `schemas` holds each column to its SDK's report.
- **Where Dart cannot overload, a second input takes a name of its own** beside the published one,
  as `sdk-kotlin` names a second JVM signature: `roadAccessKindOf` reads REST's values and
  `roadAccessKindOfDataApi` the Data API's, and `MapEngine.addDirections` draws an input where
  `addDirectionsResult` draws an answer handed over, as `addPlacesResult`, `addIsochronesResult`,
  `addSuggestionsResult` and `setPointsOfInterestResult` do beside theirs, and `positionAtMeters`
  places a distance along a line where `positionAtMetersRoute` places it along a `FollowedRoute`,
  read off the measurement the route keeps from when it was followed, where both native SDKs
  overload one name on the input's type and the result's.

## 6. The layout law

One kind of file per directory, the topic being the directory above it:

```
packages/mountaya_geo/lib/src/profile/rules/
packages/mountaya_geo/lib/src/search/engines/
packages/mountaya_geo/lib/src/navigation/contracts/
packages/mountaya_geo/lib/src/navigation/testing/
packages/mountaya_navigation_flutter/lib/src/guidance/engines/
packages/mountaya_navigation_flutter/lib/src/navigation/engines/
packages/mountaya_navigation_flutter/lib/src/seams/engines/
packages/mountaya_elements_flutter/lib/src/map/engines/
packages/mountaya_elements_flutter/lib/src/edit/rules/
packages/mountaya_elements_flutter/lib/src/renderer/widgets/
```

| Kind | Holds |
| --- | --- |
| `contracts` | interfaces and the value types they exchange |
| `engines` | machines that hold state across time, and a seam's platform implementation, which reads the platform and decides nothing |
| `rules` | pure functions that decide something; the default |
| `widgets` | Flutter widgets, in `mountaya_elements_flutter` only |
| `testing` | published test doubles, such as the scripted navigation engine and the scripted map surface |

The kinds are closed, and the set a package may use follows from what it is:

| Package | Kinds |
| --- | --- |
| `mountaya_client`, `mountaya_geo` | `contracts`, `engines`, `rules`, `testing` |
| `mountaya_admin` | `contracts`, `engines`, `rules` |
| `mountaya_navigation_flutter` | `contracts`, `engines` |
| `mountaya_elements_flutter` | `contracts`, `engines`, `rules`, `widgets`, `testing` |

`rules` is the default for anything that decides something, and `engines` is what a rule is not.

**`seams` is a topic, not a kind**, with kinds beneath it like any other, and it is the only topic
in which the environment is read (§7). Each plugin's channel-backed engines sit there, since a
platform channel is the environment.

**`renderer` is the elements package's one topic that knows `maplibre_gl` and Flutter's rendering.**
`map/` holds `MapEngine`, the layer registry, the map's values and the `map` layer's rules, and
names neither; `edit/` holds the editing engine's magnet; `seams/` holds the device's geolocation,
its time zone, its way of opening a link and the Dart half of MapLibre's request hook, each over the
plugin's channel, and the device's language, read from Flutter's platform dispatcher; `renderer/` holds the
widgets, the renderer that draws `MapEngine`'s state on `maplibre_gl`'s map, and the rules that turn
a token into a `Color` or a glyph into a path. A test of `renderer/` loads the platform view, so it
runs on a device (§9), and every other test of the package runs on the host.

**The admin unit is laid out as the core is.** Its hand-written code is three topics: `transport/`,
whose `engines/` holds the extension that hangs the unit's group on `Mountaya`, as the core's
`transport/engines/` holds `Mountaya`; `webhooks/`, a delivery's signature header under
`contracts/` and its reading, verification and construction under `rules/`; and `server/`, the
library and the stub of the unit's compile-time barrier (§4), which gathers `constructWebhookEvent`
from `webhooks/` as the core's `server/` gathers the secret key.

**The generated directories are outside the law.** `packages/mountaya_client/lib/src/generated/`,
`packages/mountaya_admin/lib/src/generated/` and `packages/mountaya_geo/lib/src/generated/` are laid
out by the printer, and each plugin's Pigeon output by Pigeon, and a regeneration would undo any
other layout.

**A closed family is one library.** Dart's `sealed`, `final` and `abstract final` hold a hierarchy
within one library, so a closed family, the error ladder, the credential shapes and the kinds of
session token, the GeoJSON geometries and the records an event stream's framer ends among them, is
one library whose members sit in `part` files beside it. The structure gate accepts `part` only in a
library whose own declaration is `sealed` or `abstract final` and whose parts each declare a member
of it, and refuses it anywhere else.

**A rule in a Flutter package names a Flutter or `maplibre_gl` type, or belongs to the `map` layer,
or it belongs in Geo.** The elements binding holds no rule the geo layer could hold: a rule that
names neither is one `sdk-swift` and `sdk-kotlin` need too, where a `BoxConstraints` breakpoint is
not. One exception is the siblings' own placement. A rule of the
map and editing engines, which a `map.*` capability proves, is the binding's even where it names no
renderer type, because the contract gives it to the engines that drive a renderer and the
renderer-free geo layer has no map to apply it to: it sits under the topic of the engine it serves,
`edit/rules/` for the magnet that `map.edit.snap` proves. The navigation package holds no rule at
all, so it uses no `rules` kind: the device engine's guidance, the engine that says each prompt
once, is its own, under `guidance/engines/`, and the plan it says and the rule that says which
prompt is due are Geo's, under `navigation/rules/`, since `geo.navigation.prompts` proves them and
a capability of the geo layer is never a Flutter package's (§7). Neither native side of either
plugin holds a rule.

**The public libraries are the files directly under `lib/`**: each package's barrel,
`lib/<package>.dart`, in the client the three surface libraries and in the admin unit its
`admin_schema.dart` (§3). Everything else is under
`lib/src/`, which Dart's own tooling treats as private. Each topic holds one library named after it,
`lib/src/<topic>/<topic>.dart`, beside its kind directories, which exports the topic's published
names with `show`, so every published name is written down where the topic is; the barrel exports
each topic's library and nothing else, so two topics never edit one file.

**The gate** is `tool/lint_file_structure.dart`, run as `mise run lint:structure` once at the
repository root rather than per package. It enforces the directory kinds and the set each package
may use, `snake_case.dart` filenames each named after the file's primary declaration, a topic's
own library beside its kinds, `part` only for a closed family, no empty directory, the public libraries only directly under `lib/`, and a
test at the mirrored path under the package's `test/`, the runners under `test/conformance/` and the
tests of the printed surface as a whole under `test/generated/` excepted.

The reason is the ports. Finding every rule under a topic is a directory listing here, where under
a topic-only layout it is a reading exercise over the whole tree.

## 7. Boundary rules

Each is an assertion a test makes against the tree, and each names the failure it catches.

| Package | Never |
| --- | --- |
| `mountaya_client` | imports `package:flutter`, `dart:ui`, `maplibre_gl` or another Mountaya package, the admin unit included; names a product concept; reaches `package:http` or `dart:io`'s `HttpClient` outside the transport |
| `mountaya_admin` | imports `package:flutter`, `dart:ui`, `maplibre_gl`, `package:http`, `dart:io` or a Mountaya package but `mountaya_client`; constructs a `Mountaya`, since it extends the one it is handed |
| `mountaya_geo` | reaches the network; names `Mountaya`, the transport or `SessionTokenEngine`; imports `package:flutter`, `dart:ui`, `maplibre_gl` or `mountaya_admin`; reads the environment outside `seams/` |
| `mountaya_navigation_flutter` | imports a Flutter library but `services.dart` and `foundation.dart`; imports `maplibre_gl`, `mountaya_elements_flutter` or `mountaya_admin`; calls `package:http` or constructs a `Mountaya`; imports Material, Cupertino, `material_ui` or `cupertino_ui`; depends on a location or speech plugin; holds a rule, in its Dart or its native sides, the guidance's plan and prompt due included, which are Geo's; names a navigation library or a sibling SDK's type |
| `mountaya_elements_flutter` | calls `package:http` or constructs a `Mountaya`; imports Material, Cupertino, `material_ui` or `cupertino_ui`; imports `maplibre_gl` outside `renderer/`; imports a map engine other than `maplibre_gl`; imports `mountaya_navigation_flutter` or `mountaya_admin`; depends on a state-management, location or map-plugin package; adds a map layer anywhere but through the one registry that reads `geo.layers.order`; holds a rule that names no Flutter or `maplibre_gl` type and that no `map.*` capability proves; holds a rule in its native sides |

**Source scans, not behaviour assertions.** A rule that holds only where someone remembered it is a
convention, and a convention does not survive six months of edits. The package list each suite
walks is read from the root `pubspec.yaml`'s `workspace:`, never kept by hand: a hand-kept list is
the one that misses the package added next. The native sides are scanned too: their Swift and
Kotlin files under `ios/` and `android/` may hold Pigeon's output and the code that answers it, and
a scan refuses a Mountaya rule's vocabulary there, a fixture's constant or a contract name, since a
seam reads the platform and decides nothing.

**The resolution walk is the half that cannot be skipped.** A source scan passes on a package that
reaches a forbidden dependency transitively, and the three pure packages sit in a workspace where
Flutter is one `pubspec.yaml` line away. The workspace's one `pubspec.lock` names everything any
member resolved, so the walk reads the graph `dart pub deps --json` reports, each package with the
packages it depends on, and follows the edges from each member, then reads the pure resolution's
own lock (§2). It fails on a path to `flutter` from `mountaya_client`, `mountaya_geo` or
`mountaya_admin`, on a path to `maplibre_gl` from anything but `mountaya_elements_flutter`, on any
edge from the elements package to the navigation plugin, and on a path to `mountaya_admin` from any
other package, so an app links the admin unit only where it names it; and the pure resolution holds
the three pure packages. That walk, not the directory layout, is what makes "a Dart backend
installs no UI toolkit" a checkable claim, and "an app that draws a map links the core alone"
another: a backend that only receives webhooks or mints sessions adds `mountaya_admin` beside the
client, and the pure consumer resolves it with the Dart SDK alone, as such a backend does.

**`mountaya_elements_flutter` brings no design system.** It draws with
`package:flutter/widgets.dart`, its own painting and Geo's tokens, never Material or Cupertino nor
the packages Flutter moved them to. A consumer placing a map in a Cupertino app must not inherit a
Material theme from it, and that boundary is one only a package can draw: an import decides what a
library sees, and a dependency decides what a consumer's app is themed by.

**The scan for a rule with no Flutter type is the one that does the real work.** It reads each file
under a Flutter package's `rules/` and fails where none of the file's identifiers resolves into
`package:flutter` or `package:maplibre_gl`, unless a `map.*` capability's runner names the rule,
and refuses every file under the navigation package's `rules/`, which holds none. A pure function
that drifted up here is a rule a
Swift or Kotlin port cannot reach, and it is the commonest way a binding accumulates logic that
belonged one layer down.

**No third party for what a seam does.** No `provider`, no `riverpod`, no `bloc`, no `get_it`, no
location or speech plugin, as a dependency of a Flutter package here. A state-management dependency
in a published widget package is an architecture imposed on every consumer, and a location or
speech plugin is a version pinned on consumers who very often depend on it already, with a
resolution conflict they did not cause and permission semantics the contract's rules cannot hold
it to. An `InheritedWidget` for a package's own context is fine: it is the framework's own
mechanism. An app that already reads location through a plugin of its own hands it in through an
adapter (§8).

**No `dart:ffi` anywhere** (§1), in any package or test, and no Pigeon output but its
platform-channel form.

**An outside-in suite.** Consumer packages outside the workspace depend on this one's packages by
path and compile against the public libraries only: a pure one, resolved with the Dart SDK alone,
which is also the pure resolution of §2 and takes the three pure packages, a server's minting and
receiving among what it compiles, and a Flutter app, built for Android and iOS, which takes no
admin unit, as an app that draws a map takes none. They fail on
what an inside test cannot see: a public type whose constructor is private, a public signature
naming an unexported type, a pure package that needs Flutter to resolve. The README's snippets
compile there (§10), and the Flutter app hosts the device suites that read the plugins' native
sides (§9).

**Trail is the sample app, and the app the size gate measures.** The contract's `sdk/trail.yaml`
describes the one sample app every native SDK ships: the settings it reads, the steps it does, the
identifiers its journey finds an element by, the journey every SDK's device test walks, and the
placeholder each setting is compiled in as where a build is measured, with its demo itinerary,
`sdk/trail/itinerary.json`, beside it. This SDK ships it under `examples/`, outside the workspace
and outside the layout law (§6), MIT-licensed as `sdk-typescript`'s examples are, `examples/LICENSE`
a copy of theirs, so a developer copies it freely; what follows is this SDK's mechanics, and
`trail.yaml` is what the app does.

- `examples/trail/`, the package `mountaya_trail`, is a Flutter app for Android and iOS that takes
  the four packages an app takes by path, with the overrides `consumer/flutter_app` has, their
  public libraries alone and never the admin unit. Its settings are compile-time defines, read once
  by `TrailSettings.fromEnvironment` from `flutter run --dart-define-from-file=.env`, `.env` ignored
  by git beside a committed `.env.example`, into the one value `TrailApp` takes, so the journey
  hands in its own, the replay's 100 m/s among it. Its demo itinerary is `assets/itinerary.json`,
  the contract's copy byte for byte, which its one `ItineraryResourceCache` answers for its own id.
  It reads the device's IANA time zone through the elements package's `deviceTimeZone()` (§8) as
  its screen opens and keeps the last zone it read, as `MapView`'s readout keeps its own, none
  where the device names none. Where a time cannot be written, before the first read answers,
  where the device names no zone, and where `formatDateTime` holds no zone of that name, Trail
  leaves it out, as the readout does: the progress line writes no arrival, and the cut-off writer,
  `cutoffWriterOf`, is handed to the elements as none, so they write no cut-off. No time is written
  in UTC, as ISO 8601 writes it, or as an empty word, so no frame shows a time in a zone that is not
  the device's. `formatDateTime` answers none for a zone's name alone, whatever the moment, so the
  writer is handed only where one moment written in the zone answers. Its own views over the map keep clear of the watermark's frame as
  the SDK's do: the search box starts `watermarkClearance` below the safe area's top, and the
  sheet's top, however far it is dragged, is capped at the safe area's top plus
  `watermarkClearance`, its `DraggableScrollableSheet`'s `maxChildSize` the share of the screen
  under that line, which the journey's device test holds. It keeps no copy of the map's refusal of
  access: its notice reads the engine's own `MapState.isAccessRequired`. What Flutter reaches only
  through a plugin and this SDK leaves to
  the app, asking for when-in-use location access and keeping the screen awake while it navigates,
  goes through one method channel of the app's own, `trail`, answered by its Swift on iOS and its
  Kotlin on Android, with no plugin and no dependency. It declares no background mode; the README
  says how an app opts in.
- `examples/trail_session/`, the package `mountaya_trail_session`, is the session server
  `mise run trail:session` runs on the Dart VM: `dart:io`'s `HttpServer` on `127.0.0.1:8787`,
  which reads both keys from the shell, refusing to start with one sentence naming each one
  missing, and answers `POST /session` with the `Session` `postSession` mints through
  `mountaya_admin` for the publishable key, minted without `user_id`, so the secret key never
  reaches a device; another path answers 404, another method 405, and a failed mint 502 with no key
  and no token. `mise run test:pure` resolves, analyses and tests it with the Dart SDK alone, beside
  the pure consumer, its tests answering the client through `MockClient`.
- Each step's code is marked `// trail: <id>`, and the scenario gate, `tool/lint_trail.dart`, run
  as `mise run lint:trail` among the gates, reads `trail.yaml` from the contract checkout and fails
  on a step it lists for Dart that no marker under either package names, on a marker that names no
  step, on a value shaped as a key or a session token in either shape `sdk/SPEC.md` gives one, a
  credential's prefix and 32 lowercase hex characters (its §1), or a session token as a studio
  host reads it, `sess_`, its payload as unpadded base64url JSON, which the gate decodes to a JSON
  object, a `.` and its signature (its studio section), in any file under `examples/` git commits,
  as the contract's rule reads committed files alone: a developer's own `.env` and the builds'
  output, `build/`, `.dart_tool/`, Android's and iOS's own build directories and the files Flutter
  writes beside the sources, are never read, so a key a developer sets fails nothing; on a copy of
  the demo itinerary that differs by a byte, and on a missing
  `examples/LICENSE`, whose bytes `lint:licence` holds to `sdk-typescript`'s. The gates that read
  the consumers' sources read the examples' too: the format check, the analyzer, which
  `lint:analyze` runs over each example once it has resolved it, the language gate, the
  suppression count and the `dart:ffi` scan. The format check resolves nothing: it formats each
  file at the language version its own package's pubspec states, the one `pub get` would record,
  since `dart format` formats a file of a package nothing has resolved at the newest version its
  SDK knows, whose style differs, and Trail, which only its builds and the analyzer resolve, would
  otherwise pass in a tree that has built it and fail in a fresh clone.
- The journey is `examples/trail/integration_test/trail_test.dart`, `trail.yaml`'s `journey` with
  its checks in order: no setting, the demo itinerary, the replay at 100 m/s, a waypoint
  instruction naming one of its `waypoints`, and the arrival within 30 s of the press on Start.
  `mise run test:device` runs it after the consumer's suites (§9).

**The public API has a baseline.** Each public library's exported declarations, printed from the
analyzer by a gate under `tool/`, are kept at `tool/api/<package>.txt` and compared on every run;
`mise run api:update` rewrites them after a deliberate change, and a break needs the version bump
§10 names. A declaration annotated `@internal` (`package:meta`) is left out of it: a member of a
published type that only its own package reads, such as `MapEngine`'s renderer hooks, which Dart
cannot hide behind a library, is scoped to its package by the annotation, which the analyzer holds
any other package to, and is no API a consumer has.

**What another SDK hides, this one does not publish.** A name `sdk-swift` and `sdk-kotlin` keep
internal is kept out of every library a consumer imports here too, in one of three ways. A name only
its own package reads is `@internal`, or private where nothing outside its library reads it, an
argument keeping its value where a field goes. A name a sibling package needs is package-scoped: it
stays under `lib/src/`, exported by no public library, and the sibling imports it through
`package:<package>/src/…`, the one `implementation_imports` exemption a sibling's file may carry,
its sentence in `tool/lib/src/gates/rules/suppression_exemptions.dart`. So are `geoEquals` and
`geoHash`, Geo's value equality the Flutter packages' values compare by; `Mountaya.credential`,
`Mountaya.mapHeaderChanges`, `Mountaya.readMapAddress` and `Mountaya.organizationReadBudget`, an
extension, `ClientMapReads`, beside
`Mountaya` in its own library;
the transport a unit's operations are called through, `Mountaya.operationCaller`, an extension,
`ClientUnitReads`, beside it, which the admin unit's `ClientAdmin` reads to build its `Admin`,
since the contract leaves how a unit reaches the core's transport to each SDK and publishes no name
for it; `WebhookSignatureException` and `WebhookSignatureReason`, a row of the error ladder kept
in its one library, since no class of another package can extend the root, so `on
MountayaException` catches a refused delivery, which the admin unit's barrel alone publishes,
exporting them from the client's `lib/src/`, an export the lint does not refuse, while its
verification imports them under the exemption; and `clientIdentity` and `clientIdentityHeader`; and `localeMomentText`, the moment the layers panel's
time slider reads, written by Geo's locale services, since neither native SDK publishes the moment
its panel writes through its platform's. The admin unit's printed files are the one
other place a package reads another's `lib/src/`, for the core's printed helpers, its seam's types
and its printed types, each printed as §3 says rather than counted here. A constant only a signature reads, a client's
timeout, a body's decoding threshold, a webhook's tolerance, is written into that signature as its
value. The conformance runners are held the same way: a runner of an `api: true` capability reads
the public libraries alone (§9), so an `api: false` capability whose rule is package-scoped, such as
`geo.camera.ground-meters` and `geo.layers.hovered-itinerary`, runs in a file of its own.

**The app's size has a baseline.** Trail is built in release for Android and iOS with
`--analyze-size`, and what the SDK adds to it is compared with recorded figures, so a change that
defeats tree-shaking (§3) or pulls in data the app never reads fails the gate rather than a
consumer's store review. Each setting is compiled in as its `measured` placeholder from
`trail.yaml`, a `--dart-define` each, since the compiler folds a `String.fromEnvironment` it can
see, and a build with no key would fold away every screen a key shows. The gate is
`tool/size_gate.dart`, run as `mise run size:check`, which `mise run ci` runs after `build`. It
builds `flutter build apk --release --target-platform android-arm64 --analyze-size`, one ABI being
what the analysis reads, and on macOS alone `flutter build ios --release --no-codesign
--analyze-size`, each with the defines, then reads, in the summary Flutter writes, the Dart AOT
snapshot's bytes package by package. It holds shares of that snapshot and never of the APK or the
app bundle: the native sides and MapLibre Native are compiled whole whatever an app calls, and move
with releases a consumer's own ranges choose, while the snapshot is where tree-shaking and data
apply.

Each package the workspace publishes is a share of its own, read from `workspace:` and never from a
list kept here, and held to its own figure, so one package's growth is never hidden by another's
shrink. The admin unit is among them and weighs nothing in an app, which takes none, so bytes it
adds there are a Flutter package that started linking it. Beside them, each third-party package
the SDK brings is a share of its own, recorded with the version Trail resolved: every package a
package of the SDK reaches in the resolution `flutter pub deps --json` reports for Trail that
Trail does not reach through a dependency of its own, the Flutter SDK's packages aside, `intl`,
whose date symbols `mountaya_geo` installs, `timezone`, whose zone data `formatDateTime` loads,
`http` and `maplibre_gl` among them. Data an app never reads lands in the package that carries it
and not in the SDK's, so a share that summed the SDK alone would miss it. A package the SDK newly
brings fails until it is recorded, and one whose version moved is reported and not compared. The
SDK's packages together are a reported line, and the whole snapshot is never compared: each share
is told as `name: bytes, ±delta (±%), within tolerance` or `past tolerance`, then the two totals,
the report `sdk-swift`'s and `sdk-kotlin`'s gates print.

`tool/size/<platform>.json` records each share, the whole snapshot, the Flutter version the build
was made with, and the scenario it was made to, `trail.yaml`'s `version`;
`MOUNTAYA_SIZE_BASELINE=write` records them after a deliberate change, and a platform with no
baseline fails. A baseline made to another scenario, or to none, is reported and not compared,
since a scenario that moves moves what the app does.

A share that grows past 2% of its baseline or 16 KiB, whichever is larger, fails. One Flutter
prints one snapshot from one tree, so the tolerance absorbs no noise: it absorbs the growth of a
change that adds code the app calls, so that such a change does not record the baselines each time,
while what the gate exists for is larger, a defeated tree-shake keeping the printed surface or a
data table of hundreds of KiB. The floor holds a share that is small or 0 at its baseline, where 2%
of it is a few bytes. A share that shrinks past the tolerance is told and not failed, since a
smaller app is no defect. A baseline measured with another Flutter is reported and not compared:
the snapshot is the compiler's and the framework's as much as the SDK's, so one Flutter's figures
are no baseline for another's, and a moved pin would otherwise fail the gate on bytes no change
here moved. The change that moves the pin records the baselines again. Flutter writes its summary
under `~/.flutter-devtools/`, and the gate deletes it once a platform passes and keeps it for
DevTools where one fails.

**Every hot path keeps a budget.** A hot path is work that runs per pointer frame, per camera frame
or per change: a hit-test a pointer pays for, a redraw a scrub causes, a source a change sends the
renderer again. Its failure is the one no correctness test sees, since the output stays right and
only the count of work grows, one reasonable change at a time. The contract lists every hot path
in `sdk/hot-paths.yaml`, each with the SDKs that budget it and the sentence its budget holds, and
lists Dart for ten. Each keeps a budget test in the test file of the library it budgets, titled
`hot-path budget <id>:`, that drives the path through a realistic burst, counts the work, and
asserts the count against a top-level `const <id>Budget` the same file declares, the id in
lowerCamelCase as Effective Dart names a constant (`profileCursorBudget`), beside a control that
the work still happened, since a count of zero passes over a path the test never reached. The
numbers live beside the tests and never in the contract: a rebuild here is not a SwiftUI body or a
Compose recomposition, and the before and after counts of the change that sets a number are its
review's. What a path costs in time, rather than in work, is `tool/benchmark.dart`'s, which asserts
nothing and is run by hand, on the JIT or compiled ahead of time as an app is: a position read along
a route of 6,000 vertices (`--only fix`), and a JSON body decoded on the calling isolate and off it
at sizes about the client's threshold (`--only decode`), each the median of its rounds. It reads
Geo's public library alone, which the tool package takes as a development dependency, as a Dart
backend would, so a figure it prints is one a consumer can reproduce.

| Hot path | Budget test, under its package's `test/` | What it counts |
| --- | --- | --- |
| `route-measure` | `mountaya_geo`: `navigation/engines/route_following_engine_test.dart` | the measurements `cumulativeMeters` makes of each line followed, by identity, and of any other, over thirty fixes, a reroute and thirty more along two routes stating no steps, read through the package's internal `MeasureProbe`, the Dart form of `sdk-swift`'s and `sdk-kotlin`'s, which records the lines measured in the zone a test runs it in |
| `replay-measure` | `mountaya_navigation_flutter`: `seams/engines/replay_location_source_test.dart` | the measurements a route of 2,000 vertices costs as it is followed and walked sixty ticks by `ReplayLocationSource`, by identity and of any other, read through Geo's `MeasureProbe`, beside the sixty positions the walk stated, each farther along |
| `hover-hit-test` | `mountaya_elements_flutter`: `map/engines/map_engine_test.dart` | `ScriptedMapSurface`'s queries a frame of five pointer moves costs over the itinerary's layers, and none while nothing listens |
| `channel-queries` | `mountaya_elements_flutter`: `renderer/engines/map_libre_surface_test.dart` | `queryRenderedFeatures` calls a frame of five moves makes on the recording platform, on a miss and on a hit |
| `source-pushes` | `mountaya_elements_flutter`: `renderer/engines/map_libre_surface_test.dart` | `setGeoJsonSource` calls a change to one source and a scrub frame each make |
| `pin-images` | `mountaya_elements_flutter`: `renderer/engines/map_libre_surface_test.dart` | `addImage` calls per marker look over forty markers moved thirty times |
| `profile-cursor` | `mountaya_elements_flutter`: `renderer/widgets/itinerary_profile_test.dart` | over sixty scrubbed samples, the paints of the chart's and the navigator's curve, and the rebuilds and paints of every part the cursor does not move |
| `scrub-root` | `mountaya_elements_flutter`: `renderer/widgets/itinerary_profile_test.dart` | the rebuilds of the profile and of every element between it and its chart over sixty scrubbed samples |
| `panel-rows` | `mountaya_elements_flutter`: `renderer/widgets/poi_panel_test.dart`, `renderer/widgets/layers_panel_test.dart` | the rows, cards and switches a zoom note, a sibling's press, a release of the time slider and the host's own redraw rebuild of those they leave as they were |
| `zoom-threshold` | `mountaya_elements_flutter`: `renderer/widgets/poi_panel_test.dart` | the POI panel's redraws over a zoom sweep from 10 to 16 in tenths, a jump and a settle a frame |

A rebuild and a paint are counted through Flutter's debug hooks, `debugOnRebuildDirtyWidget` and
`debugOnProfilePaint`, set around the burst and reset however it ends, and read as each fires,
since an element a later frame lets go of reads nothing afterwards; a query, a source sent again
and an image added are counted on the recording platform the surface's tests drive. The gate is
`tool/lint_hot_paths.dart`, run as `mise run lint:hot-paths` among the gates. It reads the entries
listing `dart` from the contract checkout, refusing a list of any other shape, and every
`*_test.dart` under each member's `test/` and `integration_test/` and each consumer's, parsed with
the analyzer rather than matched as text, so a title in a comment or a string counts for nothing.
It fails on a listed hot path with no live budget test, on a budget test naming a hot path the
contract does not list for Dart, on one that passes its constant to the matcher of no `expect` or
`expectLater`, on one whose file declares no such `const`, and on one switched off by a `skip:`
on its call or on a `group` around it at any depth, or by a `@Skip` on its library; its tests
plant a source for each. `MOUNTAYA_REQUIRE_SCHEMAS` refuses an absent checkout, and without it an
absent list leaves each budget test held to its constant alone.

**Suppressions are counted.** An `// ignore:` or `// ignore_for_file:` outside the generated
directories appears only as an exemption the gate counts, each with the sentence that makes it
true. A suppression with no sentence is a claim nobody made.

**What the analyzer does not refuse, a gate does.** No lint refuses `!`, a `late` on a mutable
field, `debugPrint` or `dart:developer`'s `log`, so `tool/lint_language.dart` reads every
hand-written file for them, tests included. One name in two files is exempt, each with its
sentence, keyed by the file and the name: the debug build's report of a failure dropped for want
of an `onError` (§8), and its test, which reads that report through `debugPrint`, Flutter's own
seam for it.

**Every public member is documented.** Each package's `analysis_options.yaml` names
`public_member_api_docs`, which `mise run lint:analyze` holds at `--fatal-infos`, so a public
declaration with no documentation comment fails the analyzer, as swift-format holds `sdk-swift`'s.
A package whose options drop the rule would pass that analyzer without a word, so the language
gate also fails a package whose options do not enable it, by name in its `linter:` rules.

**Determinism is a boundary too.** `DateTime.now()`, `Stopwatch`, `Random`, `Platform`, the ambient
locale (`Intl.defaultLocale`, `Intl.systemLocale`, the `PlatformDispatcher`'s locales) and every
platform channel are refused outside `seams/` and the clock and random-source seams (§4); the
elements' layers panel, the one widget that reads the time, reads it through `package:clock`'s
`clock`, a dependency of the elements package for that alone. A rule
that reads the environment cannot be held to a fixture and cannot be reproduced by a second
language, and an ambient locale in a formatter is the specific case that makes a conformance run
pass on one machine and fail on another.

## 8. The elements family and navigation

The contract's geo layer, the headless state over it, the navigation engine, the map engines and the
widgets. One question places every piece: would `sdk-swift` and `sdk-kotlin` need it too? If they
would, it is not in a widget, because a behaviour inside a Flutter widget is one only this SDK has
and no fixture can reach.

### The geo layer

Every `geo.*` capability is a pure function over data or an engine a fixture scripts. The rules are
`sdk/SPEC.md` §7 and §14, proven by the `geo.*` fixtures, and are not restated here; what follows is
what they mean in Dart. A fixture that scripts an engine states its steps under `input.steps` on a
virtual clock (§10 of the contract), so every Geo engine waits with `dart:async`'s `Timer` and reads
the time from `package:clock`'s `clock`, both of which a zone overrides: a runner drives the script
with `fake_async`, elapsing the virtual clock between steps, and no engine reads a wall clock or arms
a timer a test cannot reach. That zone-scoped time is the timer seam the rest of this document
names.

- **Distance is the great-circle distance** on the radius `geo/geodesy.json` declares, from
  `dart:math`, and every other distance is that function or a sum of it. No geodesy package from
  pub is used: its radius and ellipsoid are its own, and a distance a user reads has to agree with
  the other SDKs to the fixture's tolerance. Ground resolution is the one exception the contract
  makes, Web Mercator's sphere on 512-pixel tiles, and it is one function too. A position that
  names no place, short of a longitude or a latitude or with either not finite, measures `NaN` and
  throws nothing, and the term under the root is held to 0 to 1, where rounding leaves it a hair
  outside for two antipodes or one place written on both sides of a pole, as `sdk-swift` holds it.
- **A Geo value compares as the contract compares a route.** Dart's own `==` compares a `List` by
  identity, holds `NaN` unequal to itself and `0.0` equal to `-0.0`, which is none of what
  `geo.camera.route-content` asks. So every value Geo derives defines its equality structurally,
  `NaN` equal to `NaN` and 0 another than -0, as both native SDKs do, and every rule that reports
  only a change reads that equality (`sdk/SPEC.md` §7). A value is the same as itself before anything in it is
  read: `geoEquals` and the hand-written `==` of the values a map diffs, `GeoJsonFeatureCollection`
  and `GeoJsonFeature`, answer `true` for an identical value first, so a map that diffs an
  unchanged collection against itself compares no feature. An identical `NaN` reads equal, as it
  does item by item, and `0.0` and `-0.0` are never identical.
- **Numbers and dates go through `package:intl` with an explicit locale**, never
  `Intl.defaultLocale` and never assembled digits, which are Latin digits by construction. Dart's
  core libraries carry no locale services, and `package:intl` carries its locale data inside the
  package, so a string moves with a dependency upgrade rather than with the host, and a conformance
  run gives one answer on the VM and on a device. Geo installs the date symbols it formats with on
  first use, so a consumer never calls `initializeDateFormatting`. A number is grouped from its
  locale's own minimum grouping digits, CLDR 48's, which `package:intl` does not carry: Geo holds
  them by language and by region, `sdk-kotlin`'s table value for value, so 1531 is `1,531` in
  English and `1531` in Polish, Spanish and European Portuguese, which group from 10,000, as ICU
  writes it. A tag is grouped from its own language and region whatever locale `package:intl`
  writes it in: Argentine Spanish, which `package:intl` writes in Spanish's symbols, groups 1234 as
  `1.234`, and the Portuguese of Mozambique, which it writes in Brazil's, writes `1234`. A formatter
  is costly to build, so they come from one cache, bounded because a cache keyed by locale grows
  with every locale a user passes through. A position printed for a reader is the contract's one
  exemption: its digits and decimal point are the same in every language (`geo.format.lnglat`).
- **An instant is written as a date, a time of day or both, in the Gregorian calendar.**
  `package:intl`'s `DateFormat` carries no other calendar, and the contract asks for no other
  (`geo.format.locale-services`): a locale whose own calendar is another, `fa-IR` or `th-TH`, or a
  tag that asks for one, is written in the Gregorian calendar in that locale's words and digits.
  `formatDateTime` takes a `DateLength`, a `TimeLength` or both, each the locale's own style of
  that length as the fixture names it, `dateLength` and `timeLength`: the pattern CLDR states for
  it, as `package:intl` carries it in the locale's date symbols, never a skeleton matched against
  the locale's formats. A date is `DATEFORMATS` at the length's place, full, long, medium or
  short, so `short` writes `3/14/26` in American English and `14.03.26` in German, as both native
  SDKs write them. A time of day is `TIMEFORMATS` at the length's place, short, the hour and the
  minute, or medium, the second too, on the locale's hour cycle: `package:intl` reads no setting of
  the device's, so Auckland's 13:00 is `13:00` in German and `오후 1:00` in Korean whatever clock the
  device is set to. A time has no long or full length, since those styles name the zone (`z`,
  `zzzz`), which `package:intl` writes as nothing, and no pattern Geo builds holds `z` or `v`. A
  date with a time is the locale's own join, `DATETIMEFORMATS` at the date's place, its `{1}` the
  date's pattern and its `{0}` the time's, each put in once as it stands, since a join may quote
  words of its own: never the join of the time's length and never a separator of Geo's, so French
  joins a short date and a medium time with a space, `14/03/2026 05:45:00`, where its join of the
  medium length would take a comma. Neither length named writes the long date, as `formatDate`
  wrote and both native SDKs write. An hour cycle a tag names of its own, `-u-hc-`, is outside the
  contract, and `package:intl` does not read it: `en-US-u-hc-h23` writes English's 12-hour clock,
  as `java.text` does, where Foundation writes a 24-hour one.
- **A date in French is set in French typography, in one home.** `package:intl` writes `1 janv.
  2027`, and French writes `1er janv. 2027`, its spaces no-break ones so the date never breaks
  across two lines (`geo.format.locale-services`). Geo applies the rule to the pattern it formats
  with, never to the text it writes, for every tag whose language is `fr`: every space of the
  pattern's literal text, a thin and a narrow no-break space among them, is a no-break space, the
  join of a date and a time included, and where the instant falls on the first of its month in its
  zone, a day written as the one field `d` beside a month is the quoted `'1er'`, so a day in two
  digits, `01/01/2027`, holds no ordinal (`frenchDatePattern`). Every field is still the locale's
  own. `localeDateText` is the one home of every date Geo writes for a reader, `formatDateTime`,
  the readout card's window and the time slider's moment among them, and it caches a French
  pattern once for the first of a month and once for every other day, so a write builds nothing.
  `lint:boundaries` holds it the only one: a package's library, and an example's or a consumer's
  library or executable, that names `DateFormat` or calls one of Flutter's localizations' date
  writers is refused, the home alone excused with its sentence, and a test builds the date it
  expects as it likes. Every other language reads as `package:intl` writes it.
- **A unit is written from one table.** `package:intl` has no unit formatter, so Geo holds the
  contract's table value for value, `geo.profile.unit-formatting`'s `unitPatterns` and
  `minimumGroupingDigits`: CLDR 48's patterns for the seven languages Geo's locales are keyed by,
  with CLDR's minimum grouping digits, every value rounded half away from zero on its decimal value
  (`roundingMode`) before `package:intl` writes the digits. A unit converts through the exact
  value that defines it, never a rounded factor, and the unit ids are the contract's, ECMA-402's
  with its stated exceptions.
- **Text is matched by what was written.** A Dart `String` is indexed by UTF-16 code unit and
  compares its code units, so two spellings of one text under canonical equivalence are two texts,
  as `sdk/SPEC.md` §7 holds them. The search rules read `runes`, code points with their
  combining marks, and fold each one as the contract folds it (`geo.search.highlight`); a fold that
  decomposes reads the canonical decomposition, composition and combining-class tables of Unicode
  16.0.0, written as Dart in the search topic by `tool/unicode_tables.dart` from the Unicode
  Character Database, since Dart's core libraries carry no normaliser and the platform's would
  differ by host. The normaliser built on them passes every case of Unicode's own
  `NormalizationTest.txt` for that version. A code point joins the segment before it where it is a
  combining mark, or where composing the two writes another text than composing each alone, which
  the tables say only a code point that composes with one before it can do: a Hangul vowel or
  trailing consonant, the second of a primary composite, or one whose decomposition begins with
  either or with a mark, so every other code point starts a segment with no composition run. A
  search round folds its query once and matches every row's title against that fold. A glyph's
  fallback badge counts extended grapheme clusters through `package:characters`.
- **Sorting in a reader's language needs a collator, and Dart has none.** The services' chips and
  the amenity filter sort by the reader's name for a service, collated in the scope's locale, as
  `geo.profile.amenity-filter` reads it. Dart carries no collator and `dart:ffi` to ICU is refused
  (§1), so the rule sorts by a fold of its own: the letters first, case and accents set aside, a
  sharp s read as `ss` and a stroked or ligatured Latin letter as its base; then the accents; then
  the case, lower first; two names still equal keeping the order they were offered in. It passes
  every case and orders the elements' own words as ICU does, and §11 records it as a departure.
- **A time zone is an argument**, never a read of the ambient zone: a `DateTime` knows UTC and the
  host's local zone alone, and the viewport rule reads the zone name it is handed, under the name
  the platform reports for it, a link the tz database keeps included, from the contract's full
  table, its `zoneViewports` and the `reportedZoneNames` a runtime reports in another form
  (`geo.timezone.viewport`). An
  instant is placed in its zone through the tz database as `package:timezone` carries it, its full
  data set, which Geo installs on first use where no data set of that package is installed, so a
  consumer never calls `initializeTimeZones`, and a data set a host installed first is kept and
  read; the names of Coordinated Universal Time are read without it. The zone places the date and
  the time of day alike, from the wall time at the offset the zone keeps at that instant, so
  midnight UTC on 14 March 2026 is the 13th at `20:00` in New York. The set holds every zone and
  every link the tz database keeps for an older name, so `Asia/Calcutta`, `US/Eastern` and
  `Europe/Kiev` answer as their zones do, as in both native SDKs, with each zone's offsets from its
  history through 2037, the last year the tz data 2026e `package:timezone` 0.11 carries is compiled
  to: an instant after 2037 takes the offset that year ends on. Its data is about 431 KB, compiled
  only into an app that calls `formatDateTime` or `prepareFormatDateTime`, and a name it holds no
  zone of answers `null`, as both native SDKs answer for a zone their platform lacks. Decoding the
  set costs some 4 ms on a desktop computer (3.7 to 4.0 ms measured on an Apple M1 Pro, AOT),
  several frames on a phone, on the isolate that asks first, so `prepareFormatDateTime()` decodes it
  on another isolate with `Isolate.run`, which hands the zones back without a copy, and installs
  them where no data set is installed yet, the calling isolate paying the install alone, some tens
  of microseconds; a `formatDateTime` that runs before that decode ends decodes on its own, and a
  set installed meanwhile, by the host or by that call, is kept. A call made while a decode is
  under way answers that decode's future, and a decode that fails installs nothing, leaving
  `formatDateTime` to decode on its first call. The elements call it once their first frame is
  drawn (§8 "Widgets").
- **A tile layer draws at the rank its source layer declares**, and the table is one a consumer can
  patch, never a `const` map. The twelve bands are the contract's `layerRankBands`, as `LayerRank`
  holds them (`geo.layers.order`).
- **The elements' words, tokens and glyphs are Geo's.** Printed from the contract's tables (§3),
  they are read by Geo's rules: a word through `WordBundle.elements` under the scope's language with
  its fallback (`geo.i18n.bundle-resolution`), a counted word through `countedText` and a template
  through `filledText` (`geo.i18n.counted-words`), the scope through `ElementsScope` nested by
  `scopeOf` (`geo.i18n.nested-scope`), a token under a `ThemeScheme` through `themeTokenValue`
  (`geo.style.theme-tokens`), and a glyph through `GlyphSet`, its markup parsed and painted by the
  `geo.icons.*` rules. A language these rules take is REST's `Language`, as both native SDKs type
  it, the scope's, a bundle's resolution and a counted word's, a host's words keyed by it, and the
  one `labelLanguage` reads off a tag and `labelLanguages` lists: an open extension type over the
  wire's spelling, so a language a later contract adds reads through, and a string a reader holds is
  read as one through `labelLanguage`.
- **A rule over an itinerary reads the wire's own values**, as both native SDKs' do:
  `profileCharacteristics` and `committedPace` fold the REST segments `getItinerary` answers,
  `buildInfoBands` reads a REST `ItinerarySegment`'s line and `selectBoundary` a REST `Boundaries`'
  box, each typed rather than generic over a reader the caller hands, and
  the waypoints' planned stops, with no value of Geo's own between them, and
  `roadAccessFeatures` cuts a segment's restricted stretches into GeoJSON features whose `kind` is
  the contract's spelling of their `RoadAccessKind`, the property the itinerary tiles' stretches
  carry, which `roadAccessColor` colours. A reader's `UnitPreferences` holds the wire's own
  vocabulary, `UnitLength`, `UnitPace`, `UnitSlope` and `UnitTemperature`, aliased from
  `rest_schema` so a consumer names them from Geo, and `distanceTicks` reads a `UnitLength`: a value
  written as text does not compile, and a value a later contract adds reads as the default its
  formatter names.
- **A layers picker lists the map studio's four sections, and its time is a pin the selection
  holds.** `layersPanelSections` answers the terrains, the enrichments but the points of interest
  (`poisOverlaySlug`), the classic overlays of one category at a time with `categories` for the
  switch between them, opening on `picked` where it names a listed category, else on the category
  holding the selected overlay, else on the first, and the time where `offersTime` says the host
  offers it; every section is headed by a word alone (`geo.layers.picker-rows`). `LayersSelection`
  holds `instant`, compared as a moment whatever zone it is written in, and
  `LayersSelectionEngine.setInstant` pins it as a command like any other, driving
  `LayersSelectionTarget.setInstant` (`geo.layers.selection-instant`); a target an app writes gains
  that member, which below 1.0 is a minor's break. No rule of the time reads a clock: each is handed
  the clock's reading as a `DateTime`. A `DateTime` holds no `NaN`, so no Dart clock reads no
  instant: `overlayInstant` always answers a moment, and `timeSliderWindow` lays out a track of no
  instant only where the track would reach past the instants a `DateTime` holds, 8.64e15
  milliseconds from the epoch either way, the same track an SDK whose instant holds `NaN` lays out
  for a clock that reads none. The runners answer a case whose clock reads `NaN` by that type
  (`sdk/SPEC.md` §10): the moment is the pin alone, and the window is laid out on the last instant a
  `DateTime` holds, whose track holds none. A pin that names no instant is no `DateTime` either, and
  its runner pins none.
  `timestampedSources` edits each address as text, its own reader of a query component's escapes
  answering no name rather than throwing for one that does not decode, and writes the instant as
  `2026-03-14T09:26:53.900Z` does, percent-encoded.
- **The terrain is read off the elevation tiles in Dart, from the platform's pixels.**
  `aspectCardinal` names an aspect's `AspectCardinal`, an enum whose `id` is the contract's `N` to
  `NW` (`geo.terrain.aspect-cardinal`); `decodeElevation` reads a pixel `[R, G, B]` by an
  `ElevationEncoding`, an open extension type over the TileJSON's word, `mapbox` where it names
  none and no height under any other (`geo.terrain.elevation-decode`); and `elevationTilesAt` and
  `terrainFromElevationTiles` read the five places and their bilinear heights over an
  `ElevationSource`, its tiles' pixels handed as `Map<ElevationTile, Uint8List>`, each tile's RGBA
  bytes four a pixel, row by row from the north, the very buffer `dart:ui`'s
  `toByteData(format: ImageByteFormat.rawStraightRgba)` writes, so a decoded tile is read with no
  copy, answering a `TerrainReading` (`geo.terrain.elevation-sample`). Decoding a tile's bytes is
  the elements package's, through the map's surface (below): Geo starts from the channels and runs
  on the VM.
- **A map's organization decides its watermark and nothing else, by Geo's rule.**
  `organizationWatermark` answers the `Watermark` a map draws, or none, from an `OrganizationRead`,
  `waiting`, `answered`, `timedOut`, `failed` or `noKey`, and the organization's `white_label`
  (`geo.organization.watermark`): `timedOut` is a read whose first attempt has waited one attempt's
  time budget with no answer, its further attempts going on or not, which draws the mark until a
  later answer says white label, and a read past the transport's own budget is `failed`. The mark's
  frame is measured from the top-left corner of the map's safe area, `watermarkInset`, -4, from it
  on both axes, `watermarkWidth`, 180, wide and `watermarkHeight` tall, so `watermarkClearance`,
  the inset and the height, is how far below the safe area's top the frame ends, which an app
  laying its own view over that corner keeps clear as the SDK does: the frame's extent the contract
  asks each SDK to publish (`sdk/SPEC.md` §15), under the four names all three native SDKs publish
  it under at the top level of their geo module, `watermarkWidth` and `watermarkInset` beside the
  layout tokens `ElementLayout.watermarkWidth` and `ElementLayout.watermarkInset` they restate.
  `isWatermarkKeptClear` answers whether nothing of the map's own may lay over that frame as the read
  stands: held while the read waits and in every state that draws the mark, and released only once
  the read answers that the organization holds white label. It is public, the predicate `sdk-swift`
  and `sdk-kotlin` publish under the same name, and it is the rule a host follows to keep its own
  interface clear of the frame exactly when the SDK keeps its own clear: every view of the SDK's
  that keeps clear of a map's frame, `MapView`'s readout, marker label and credits and
  `MapControls`' stack and panels, decides whether to hold it through this predicate and no other
  test, and one that drives no map holds it as a waiting read does, so a host view handed the map's
  `MapState.organizationRead` and `MapState.organization`'s `white_label` holds and releases the
  corner on the same frame as they do. The five states are the contract's one read vocabulary,
  named alike in all three native SDKs, waiting, answered, failed, timed out and no key, the public
  type a host reads too, `MapEngine.organizationRead` and
  `MapState.organizationRead`, its `answered` holding the organization and its `white_label` beside
  it on `MapState.organization`. The rule's
  page form, `watermarkOnPage`, takes the browser document the map is drawn in, a `WatermarkPage`
  of its `origin` and `isTopLevel`, and omits the mark on a top-level page on one of
  `watermarkFirstPartyOrigins`, compared whole, the contract's case of a browser alone. No library
  publishes the page form, as `sdk-swift` keeps it `package` and `sdk-kotlin` `internal`: a Dart map
  is drawn in no browser document, so `MapView` reads the form that takes none, and the runner, an
  `api: false` capability's, imports the page form from `lib/src/` and hands it each case's page,
  so every case of the fixture proves the rule itself. No flag, no unit, no language, no base map
  and no colour is read from the organization: a map's controls, its preferences, its readout and
  its labels take their fixed defaults where the host states nothing (`sdk/SPEC.md` §7 and §15).
- **A readout's rows, a panel's layout and the words a template takes by name are Geo's.**
  `readoutRows` lays out the `ReadoutRow`s of a closed family, one library with its parts, the
  point of interest, the band, the terrain, the moment, the coordinates, the note to zoom in and
  the zone, from a `ReadoutPoi`, a `ReadoutZone`, a `ReadoutOverlay` and its band's bounds, each
  word a path the scope resolves and each figure left to the formatters (`geo.readout.rows`);
  `readoutCopy` writes the copied pair, and `readoutOverlayOf` reads the classic overlay drawn
  into a `ReadoutOverlay`, its name in the reader's language, from the catalogue, so the card's
  `State` holds no projection of it. `panelLayoutOf` answers a `PanelLayout` from the map's size
  and the panel's top inset by `ElementLayout`'s measures (`geo.panels.layout`). `filledTextByName`
  fills a template's placeholders by their names, `{min}` and `{max}`, `{start}` and `{end}`, each
  written exactly as handed, beside `filledText`, which takes the first placeholder whatever its
  name (`geo.i18n.counted-words`); and `formatHumidity` and `formatSnowfall` join the unit
  formatters (`geo.profile.unit-formatting`).
- **Each family of the elements has its rules here, named as `sdk-kotlin` names them.** For the
  controls and panels: `zoomLimitReached`, `zoomControlsDisabled`, `layersPanelSections`,
  `poiPanelRows`, `preferenceChoices`; and for the layers panel's time, `overlayInstant`,
  `timestampedSources`, `timeSliderWindow`, `timeSliderTicks`, `timeSliderRelease` and
  `timeSliderReadout`. For the search: `searchQueryChangeOf`, which says what a
  settled query asks of a search as a `SearchQueryChange`, `trimWhiteSpace`, the white space it
  trims, `searchListState`, `pickTarget`, `describePlace`, `describePoi`, `describeWay`,
  `dataLanguageFor`. For the data elements: the
  profile's chart in its 100-unit square, `profileX`, `profileY`, `profileDomain`,
  `profilePolyline`, `profileAreaPath`, `curveStops`, `stretchAt`, `slopeStretches`, `gradeAt`,
  `scrubGrid`, `clampRange`, `placeOnCurve`, `cullCrowdedLabels` and `placeSpans`; and the
  presentation rules the native SDKs keep in their renderer but that name no Flutter type, which
  `flutter-conventions` and the rule scan of §7 send here, public, so no `State` holds one:
  `isSearchListShown`, whether a search box shows its result list, the focus in it over a query
  that trims to something and that a pick has not dismissed; `movedWindow` with
  `ProfileWindowPart`, `adjustedWindow` and `navigatorStep`, the window a drag or an assistive
  technology's step leaves on the navigator; `steppedSample`, the sample a step of the
  chart's cursor stands on; `profileCursorText`, what assistive technologies read at the cursor;
  `readoutCardCentre`, where the card beside the cursor stands; and `axisLabelBox`, the box a place
  name takes under the distance axis, which `cullCrowdedLabels` reads; its strip, the
  card at its cursor and its chips, `statStripCells`, `profileReadout`, `sectionChipCells` and
  `amenityStacks`; the two tables, `itinerarySegmentRows`, `itineraryWaypointRows`,
  `segmentRowCell`, `waypointRowCell`, `amenityFilter` and `toggleAmenity`; a place's card,
  `waypointCard`, `waypointPropertyValue` and `waypointPropertyLink`; `lineBetween`, `rowAt` and
  `rowStandsFor`; `formatAltitudeRange` and `formatDistanceTick`; and `surfaceColor` and
  `wayTypeColor`. A place's web addresses in `WaypointDetails` are the text the wire sent, as the
  client's `Url` keeps it (`geo.data.itinerary-waypoints`): never rewritten, an address with no
  scheme included, and a card links one only where `isWebAddress` reads it as one. A field's
  date is read by the client's own anchor, `parseTimestamp`, so a text that names no real instant,
  a 30 February or an offset of `+25:00`, is written as it stands. This list is the native SDKs' first release, and the registry, not this list, is what
  the coverage test reads (§9).

### Engines and seams

**The headless state is the promise.** Every widget `mountaya_elements_flutter` publishes renders
state an engine holds, Geo's for the controls, the search, the data elements and navigation, and
the map's own, `MapEngine`, for a map, which names no Flutter or `maplibre_gl` type. A consumer who
wants a different screen takes the same engine and draws their own.

- **An engine has one shape.** Every engine implements Geo's interface: `state`, the snapshot,
  read synchronously; `subscribe()`, the contract's word for it, answering a broadcast `Stream`
  told every change in order, as `sdk-swift`'s engines answer an `AsyncStream`; and `close()`.
  `sdk-kotlin` folds the read and the stream into one `StateFlow`, its `state`, which §5 keeps.
  A `ChangeNotifier` or a `ValueListenable` is Flutter's foundation library and so out of Geo's
  reach (§7). A broadcast stream hands a late listener nothing, where a Kotlin `StateFlow` and a
  Swift `@Observable` hand it the current value, so each Flutter package exports
  `asValueListenable()`, the elements package's on every engine and the navigation package's on
  `NavigationEngine`, the more specific, so an app importing both meets no ambiguity; it reads
  `state` first and subscribes on its first listener, for a
  `ValueListenableBuilder` or a painter's `repaint:`; a `StreamBuilder` is given
  `initialData: engine.state`. The README says never to create a stream inside `build`, where a new
  one each frame resubscribes.
- **An engine built over another is told each state inline.** `RouteFollowingEngine` takes an
  `onChanged` it tells each state it commits, synchronously and in order, before its stream does, so
  an engine built over the machine keeps its own state in step with every change, as both native
  SDKs' machines tell theirs.
- **What makes a thing an engine is state, not size.** A rule is a pure function however large; an
  engine holds something across time, a query in flight or a session in progress, however small. A
  long widget that holds two fields and computes everything it draws through Geo is correct; a short
  one that holds a `Timer` and a pending request is not, and what it holds moves down as an engine.
- **An engine is closed by its owner.** Dart has no deinitializer, so an engine's `close` is called
  by whoever constructed it: a widget's `State` closes in `dispose` the engine it built, and never
  one it was handed. An engine closes none of the seams it was handed either.
- **Data arrives through the narrowest seam**: a function type the app wires to its client in one
  line, such as a search fetch or a route source, or plain data. Geo never names `Mountaya`, so an
  engine that needs Mountaya data takes a function: `SearchFetch` for `SearchEngine`, a
  `NavigationRouteSource` for navigation, an `ItinerarySource` for `ItineraryResourceEngine`.
- **The engines Geo publishes** are `ItineraryResourceEngine`, which reads an itinerary by id
  through an `ItineraryResourceCache` the elements share, one per client, holding sixteen and
  holding the engines that watch it weakly, as `sdk-swift`'s does, so an engine let go of without a
  close is not kept alive and asked again at every invalidation, while a closed one stops watching
  at once; `LayersSelectionEngine` over a `LayersSelectionTarget`; `GeolocateControlEngine` over a
  `GeolocateControlTarget`; `SearchEngine`, whose `state` is the `SearchSnapshot` a list shows, over
  the `SearchFetch` it is handed, its pauses waited out through the timer seam, its typing pause a
  `SearchPause`, which `SearchPause.of` builds and answers no pause below zero, so no engine is
  built with one (`geo.search.typing-pause`), `SearchPause.standard` being `searchTypingPause`, and
  its cap a `SearchLimit`, as `sdk-swift`'s and `sdk-kotlin`'s are; and navigation's
  `RouteFollowingEngine` and `ScriptedNavigationEngine`. `MapEngine` implements both targets, so the
  controls drive the map without either package naming the other.
- **A seam is an interface with an implementation that reads the platform and an `Inert` one** that
  does nothing and is still total, so a host can decline it. `InertLocationSource` is a location
  that never moves, `InertGeolocation` one that answers that no location service exists, as the native SDKs' does, and `InertNavigationVoice` a voice
  that says nothing. An app that already reads location through its own stack hands it in with
  `LocationSource.fromStream` or `Geolocation.fromFunctions`, so the SDK's seams never fight a
  plugin the app chose.
- **A native seam decides nothing the SDKs differ on, and the decisions it keeps are admitted
  here.** A seam's native code reads the device and hands it on; a choice it makes that a reader
  can hear or see is one every SDK makes alike, `sdk-swift`'s and `sdk-kotlin`'s SPECs admitting
  the same ones with the same reasons, and a choice not listed here is a defect. Four are kept, each
  stated in full where its seam is (§8, Navigation and The map):
  - **Both geolocation seams ask the platform for the precision their purpose reads**, the same in
    every SDK: a map's one fix about a hundred meters, and a navigation's fixes the satellites'
    finest at the rate the host chooses (`LocationRate`). A locate control frames the box a fix's
    accuracy spans (`map.camera.locate`), which a hundred meters answers without waiting on a
    satellite fix.
  - **The voice holds the audio half a second after a sentence ends**, 500 ms, and lets it go at
    once where it is hushed: a maneuver's prompts come in quick succession near a junction, and an
    app whose music ducked would otherwise come back up and duck again between two sentences of one
    maneuver.
  - **The voice is hushed where another app takes the audio from it**, `AUDIOFOCUS_LOSS` and
    `AUDIOFOCUS_LOSS_TRANSIENT` on Android, an interruption of the audio session on iOS: a call or
    another app's own speech takes precedence over guidance, and a sentence said over it is heard by
    nobody, so the voice stops rather than talking over the reader's call; the next prompt due is
    said as it falls due.
  - **A location source tells `providerDisabled` once each time the device's location goes off**,
    not once per fix the platform withholds: Android reports a provider disabled on every request
    and on every check while it stays off, and iOS reports `kCLErrorDenied` for each attempt while
    the services are off, and a host told the same failure each second would show the reader the
    same notice again and again.

  Beside these four, MapLibre's request hook keeps the limits only this SDK has, since the native
  SDKs reach MapLibre with no channel between: the statuses it reports, how many requests it holds
  for a host and the TileJSON it reads, each admitted with its reason where the map's requests are
  (The map), because the channel cannot carry a decision per tile.

### Navigation

**The rules are contract.** Step normalisation (`geo.navigation.steps`), the stepless route
(`geo.navigation.stepless-route`), an itinerary followed as one route
(`geo.navigation.itinerary-route`), instruction keys (`geo.navigation.instruction-keys`), the
progress numbers a user reads (`geo.navigation.progress`), the off-route distance
(`geo.navigation.off-route`), the status set (`geo.navigation.status`) and one route request in
flight (`geo.navigation.route-request`) are each a capability `sdk-swift` and `sdk-kotlin` answer
identically, confirmed in `sdk/SPEC.md` §14, so each is named here and none is restated: a rule
restated in an SDK's spec is the rule the next SDK reimplements from prose.

**A route is read into one vocabulary before any rule reads it.** `readDirectionsSteps` reads a Data
API route's steps and `readItineraryDirectionsSteps` a REST segment's into `NavigationStep`, whose
maneuver is REST's generated `ManeuverType`, open like every wire enum, or `waypointManeuver`, the
one member the vocabulary holds beyond it, `ManeuverType('waypoint')`, which no surface writes and
an adapter reads as `unknown`; a figure a Data API step leaves unselected is `null`, and a step that
states no range refuses its list, since it indexes no vertex. `followedRouteOf` answers the
`FollowedRoute` a `NavigationRoute` is followed as, measured once, its `measured` lengths the ones
every reading along it stands on, and `navigationProgressAt` reads a position on it.
`readItineraryRoute(segments, waypoints: ...)` joins a saved itinerary's REST segments into the one
`NavigationRoute` a traveller follows over all of them, each segment followed as `followedRouteOf`
follows a route and every arrival but the last said as a `waypointManeuver` named by the
itinerary's waypoint standing within `waypointProximityMeters` of where its segment ends. Its chain
order is a sort by `position` that keeps the listed order of two at one position, written over the
indices, since `List.sort` keeps no order for equal keys past a short list.

**The machine reads a position in one pass over the route.** `navigationProgressAt` and
`metersToRoute` each read the foot of the position on every stretch, and the machine needs both at
each position, so it reads each stretch's foot once and keeps both minima: the nearest foot of
every stretch for the distance that says whether the traveller is off the route, and the nearest of
those ending at or past the previous progress for the progress. Each answers what its rule answers
alone, which a test holds over loops, out-and-backs, gaps and the antimeridian. No window from the
previous progress is taken, since none answers as the full pass does for every route: the distance
off the route is the nearest of every stretch, behind the previous progress and ahead of it alike,
so the pass measures every stretch whatever window the progress took, and the nearest stretch ahead
lies any distance along a route that comes back near itself, on a loop, an out-and-back or a
switchback. What makes the pass cheap is what it reads, not how much: a `FollowedRoute` flattens,
as it is followed, the vertices that name a place into flat lists of unboxed numbers, their
longitudes, their latitudes and their measured distances, as `sdk-kotlin`'s holds them, and the pass
walks those and writes each stretch's foot over the last into one value it holds, so a position
allocates nothing per stretch where it allocated a record for each and read a boxed number per
figure; `footAround` takes each coordinate as a number for that reason, and `metersToRoute` reads
the same placement through it. The figures are the same to the last digit, which a comparison of
every reading over random routes held before and after the change. A position read along a route of
6,000 vertices, through `RouteFollowingEngine.setPosition`, went from about 240 to about 75
microseconds on the ahead-of-time code an app ships, and from about 190 to about 100 on the JIT, on
an arm64 Mac (`tool/benchmark.dart --only fix`).

**An instruction is a key and its arguments, never a sentence.** `stepInstruction` resolves a step
to a `NavigationInstruction`: a `NavigationInstructionKey`, the contract's 34 keys, `waypoint` and
`waypointPlain` among them, said for a waypoint an itinerary's route passes before its end, and the
way name, the waypoint's name or the exit it takes. Each key is its id in lower camel case, its
`id` the contract's spelling, but the one whose id is a Dart reserved word, `continue`, which is
`continue_` with a trailing `_`, as the printer writes `ManeuverType.continue_` and `dart:io`
writes `HttpStatus.continue_` (§5). The keys are fixed by the contract's version rather than by the
wire, so the key
is a Dart `enum` and a host's `switch` over it is exhaustive, which is the point: a host that maps
every key to its words is told by the analyzer when the contract adds one. The words are the
host's, or a widget's own `strings`, so the same step reads alike in every SDK and in every
language a host ships.

| Piece | Lives in | Because |
| --- | --- | --- |
| `NavigationState`, `NavigationStatus`, `NavigationError`, instructions and progress as Mountaya values | `mountaya_geo` | a widget renders them, and the elements package cannot depend on the plugin |
| the pure rules and the route's vocabulary | `mountaya_geo` | fixtures reach them on the VM |
| the `NavigationEngine` interface and the `NavigationRouteSource` it asks | `mountaya_geo` | an app codes against them without the plugin |
| the machine every engine runs on, `RouteFollowingEngine` | `mountaya_geo`, under `engines` | it follows a route on the VM with the positions a host hands it, and the scripted engine's states are a navigation's, never states a test invents |
| `ScriptedNavigationEngine`, whose route requests a test answers | `mountaya_geo`, under `testing` | an app's tests run on the VM or the host, where no native side loads |
| `DeviceNavigationEngine`, the guidance and the seams it takes | `mountaya_navigation_flutter` | the only package with a channel to the device's location and speech |
| the native sides | the plugin's iOS and Android code, printed and answered over Pigeon | they read the platform and decide nothing |

**The engine contract is one machine over the rules.** `NavigationEngine` is `state`, `subscribe()`
and five commands, `start`, `reroute`, `setPosition`, `stop` and `close`, the surface of the first
SDK's engine in Dart's idiom. Every engine is `RouteFollowingEngine`, and an engine differs only in
how it gets a route and a position. Its walk is §14's (`geo.navigation.engine-walk`):

- **The arrival** is raised where a position read on the route leaves its progress at the end, so a
  traveller who stops short never arrives.
- **Progress is read on every position while a route is held**, off the route and while a new one
  is awaited included.
- **A new route is asked for by `reroute` alone**, which the status table takes only off the route
  and never while a new route is awaited; nothing asks on its own, and a reroute that fails is not
  retried.
- **What the state reports**: a state only where it differs from the one held, by Geo's equality,
  one a command at most but for a route that lands while a position is held, which is reported and
  then read, and nothing after `close`. A position that names no place is refused with an
  `ArgumentError` naming the value; a stop forgets the route and keeps the last position, read
  against the next route that lands.
- **A failure** is a `NavigationError` of a kind, a route the source failed, carrying what it threw,
  or an empty route, whose line holds no vertex; the class is `abstract final` rather than `sealed`,
  as the error ladder is, so a kind a later release adds breaks no host. A failure is identified
  where the engine records it, as `sdk/SPEC.md` §14 says: each is equal to itself alone, its
  constructor not `const`, so two recorded apart are two whatever their sources threw, an empty
  route's included, and a state holding one never equals a state holding another, as in
  `sdk-kotlin`; `sdk-swift` keeps every empty route one value.
- **The end.** `close()` ends every stream `subscribe()` returned, and a stream taken after it
  delivers the last state and ends, as in `sdk-swift`; the state stays as it was.

**The machine is published, and is an engine of its own.** `RouteFollowingEngine(route: source,
onChanged: ...)` asks a `NavigationRouteSource`, the host's function returning a `Future`, for each
route, one request in flight, each handed an `AbortSignal` that a stop or a close aborts, so the
host's call ends with it and its answer is dropped. A request leaves once the state that asked for
it was handed on, within the command that asked, so a stop or a close an `onChanged` makes on
`routing` or `rerouting` abandons it before the source is called with it, as both native SDKs
promise. It follows a route with the positions a host
hands it, which is how a Dart server, a test or an app with its own location stack follows one, and
`DeviceNavigationEngine` is it with the device beside it. It is `sdk-typescript`'s
`NavigationEngine({ route })`, `sdk-swift`'s `RouteFollowingEngine(route:onChange:)` and
`sdk-kotlin`'s `RouteFollowingEngine(scope, route, onChange)`, the route source the same seam.

**`DeviceNavigationEngine` is the engine a Flutter app navigates with**, in Dart, and takes its seams
at construction:

- **A route source**, the function the host writes over `Mountaya.data.directions`, which is where
  the Data API's session token comes from, answering the `NavigationRoute` to follow. The other
  routes of `DirectionsResult.routes` are the alternatives, which a host that offers one on a
  reroute keeps itself.
- **A location source**, `LocationSource`, started by the first `start` and stopped by `stop` and
  `close`, each position it states read as `setPosition` reads one, a refused one thrown back to
  the source: `DeviceLocationSource`, the device's; `ReplayLocationSource`, which walks each route
  followed at a speed the host names; `InertLocationSource`, the default; or the app's own,
  `LocationSource.fromStream` among them, which tells its `onError` each position the engine
  refuses and each error on the app's stream and reads on, as `sdk-swift`'s `StreamLocationSource`
  does, and leaves each to the zone it was started in where no `onError` is given. A source is told
  of each route followed, `follow`, once the engine follows it, which a replay walks and the others
  ignore. A replay states the line's start before `follow` returns, inside the state that hands the
  route on, so the machine reads its traveller at the start of the route before it reads a position
  it held from an earlier one: a route followed again after a walk to its end is walked from its
  start, its departure said, rather than read as arrived, as in `sdk-swift` and `sdk-kotlin`. It
  then places each position by the time walked since that start, read from the device's monotonic
  clock, which no change of the device's time moves, or from the zone's `clock` where a zone sets
  one, `fake_async`'s in a test, and a clock read back in time moves the traveller nowhere. Each
  position is the one `positionAtMeters` places, to the last digit, and is found by a binary search
  over the distances the route measured as it was followed, through Geo's `positionAtMetersRoute`,
  which an app walking a route reads too, as both native SDKs publish their `positionAtMeters` on a
  followed route, so a tick measures nothing (`replay-measure`, §7): measuring the line at each
  tick cost a haversine per vertex and two lists the length of the route, about 650 microseconds a
  tick on a route of 6,000 vertices, where the search costs a fraction of one.
- **A voice**, `NavigationVoice`, with `say` and `hush`: `SpeechNavigationVoice`, the platform's
  speech in the host's words and in the `language` it is always made with, as both native SDKs'
  voice takes one, then its `fallbackLanguage`, then the platform's own voice;
  `InertNavigationVoice`, the default; or the app's own. An instruction is a key and its arguments,
  so a voice is where the host's strings turn it into words, and an instruction the host's words
  answer `null` or an empty sentence for is not said, as in both native SDKs.
  `SpeechNavigationVoice(onError:)` is told each failure of the platform's speech as a
  `SpeechException`, its `kind` a `SpeechExceptionKind`, an open vocabulary all three SDKs spell
  alike, with what the platform said in `detail` (the table below): `engineUnavailable`, told once
  for the voice, as the engine reports its failed start to `prepare` or to the first sentence said,
  every later sentence settling as failed and telling nothing; and `audioRefused`, told once for
  each refusal of the audio a sentence is said in, as the sentence settles, since the channel
  answers a sentence once, the sentence said all the same. With no `onError`, each failure is
  dropped, and a debug build writes it to the console once (below).
- **No clock of its own.** Nothing the engine decides reads the time: a position is judged by where
  it is. The one seam that waits, the replay, waits on the timer seam, the device's by default and
  `fake_async`'s where a test paces it.

**The guidance says each maneuver once, as §14 has an engine that speaks say it.** The engine
plans each route it follows with Geo's `guidancePlanOf` (`geo.navigation.prompts`): each step's
length, read from the lengths the followed route was measured with once, and its prompts, each maneuver announced from the step that leads to it
`promptMeters`, 50 m, before its end, or as the step begins where the step is shorter, the departure
as the first step begins, and nothing from the last step. A step of no length, two maneuvers on one
vertex, is not where a traveller stands with ground ahead, so the prompts laid on it would never
fall due, and it keeps none where the route holds a step of length, even where Geo's progress
names it: after a step of length they move to the nearest such step before it, after that step's
own prompts and any moved there before, each due as that step ends, its trigger 0, at the vertex
the maneuvers share; where steps of no length open the route, the departure is dropped, since it
covers no ground, and the rest move to the first step of length, before its own prompts in travel
order, each due as that step begins, its trigger the step's length; and a route with no step of
length, one of a single vertex, keeps its prompts where they are laid. The prompts are numbered
from 0 in travel order once moved, and every SDK lays out the same plan prompt for prompt. At
each position the machine reads, `duePrompt` reads the distance left to the end of the step Geo's
progress names, measured from the traveller's foot on the route, and a prompt is due where that
distance less its trigger is 5 m or less, `promptSlackMeters`, the last due prompt of the step
winning. So two maneuvers on one vertex are both said, in order, the first 50 m out and the second
at the vertex; of three or more, the first and the last are said and those between are not; and
where steps of no length open the route the departure is not said, and the last maneuver of the
opening vertex is said as the walk begins, or the maneuver that ends the first step of length where
that step is short enough for it to be due there too. Every SDK chooses a prompt by the same rule
over the same plan, and no SDK follows a navigation library, so a prompt is said at the meter Geo's
progress names in every SDK. A prompt is said once per route and only while the status is
`navigating`; a route that lands while a position is held says nothing until that position is read
on it; and a new route, a stop and a close hush the voice. The plan, its contracts `GuidancePlan`,
`GuidanceStep` and `GuidancePrompt`, and the two rules are Geo's, published beside the machine so
the navigation package reaches them through Geo's public library, as a Flutter package reaches
every rule (§2); what the device engine keeps is the engine that says each prompt once.

**The native sides read the platform and decide nothing.** Each is printed by Pigeon from one
declaration (§3), answered in Swift on iOS and Kotlin on Android, and carries values: a fix, the
permission and accuracy standing, a failure of the reader, a sentence to say, what became of it and
the platform's refusal of its audio. Fixes, standings and failures reach Dart through an event
channel whose listen starts the platform's updates and whose cancel stops them, so the listeners are
the lifecycle there too.

- **A location is read only at full accuracy.** On iOS the reader starts only while the app holds
  location access at full accuracy and reads nothing under reduced accuracy; on Android it reads the
  GPS provider, at the rate below, only while the app holds fine location, and reads nothing on
  approximate location alone. A traveller who turned precise location off is read nowhere rather
  than kilometres away, as both native SDKs read them, and the reader never asks for more.
- **The rate the device is read at is the host's choice.** `DeviceLocationSource(rate:)` takes a
  `LocationRate`. `navigation` (`Navigation` in Kotlin) is the default: every fix the platform reads
  for a navigation, on iOS at `kCLLocationAccuracyBestForNavigation` with no distance filter, and on
  Android from the GPS provider every 1,000 ms whatever the distance moved. `walking` (`Walking`)
  reads fewer fixes for a traveller on foot: on iOS at `kCLLocationAccuracyBest` with a 5 m distance
  filter, and on Android from the GPS provider every 2,000 ms once the device moved 5 m. Both rates
  read iOS's location as a fitness activity (`activityType` `.fitness`) and never let iOS pause the
  updates on its own. Why 5 m: a maneuver's prompt falls due 55 m before it, its 50 m trigger plus
  the 5 m of slack it is read with, so the fix that says it on time lands between 55 and 50 m
  before the maneuver. Android hands a fix on only once both its time and its distance have passed,
  so up to 2.5 m/s (9 km/h) the 5 m hold a fix back and two fixes stand 5 m apart; faster, the 2
  seconds do, and fixes stand farther apart than the prompt's slack, which is why the rate is a
  walker's. The channel carries the rate to the native reader in `setRate`, sent before the stream
  is listened to, as `setBackgroundUpdates` is.
- **Speech is the platform's.** `AVSpeechSynthesizer` on iOS, with the audio session's voice-prompt
  mode and other apps' audio lowered while it speaks, and `TextToSpeech` on Android, with audio
  focus taken the same way and sentences queued until the engine has started. Each native side lets
  the audio go half a second after the last sentence settles, unless another starts meanwhile, as
  `sdk-swift`'s and `sdk-kotlin`'s voices do, so other apps' audio stays lowered across prompts said
  back to back rather than swelling between them. That half second is the native side's, because
  the release waits on the platform's own word that its engine has gone quiet, an utterance
  starting on Android and `isSpeaking` on iOS, which no message carries, so no Dart test reaches
  it. The voice is hushed natively too, as both native SDKs' voices are, where the platform takes
  the audio away: on Android a loss of the audio focus, for good (`AUDIOFOCUS_LOSS`) or for a moment
  (`AUDIOFOCUS_LOSS_TRANSIENT`), a call or another app's own prompt, and on iOS an interruption of
  the audio session as it begins, a call or an alarm; each sentence waiting, and on iOS each still
  being looked up, settles as interrupted. That hush is the native side's, because the platform
  tells the loss to the speech engine's own listener as the engine is cut off, and a sentence it
  went on saying while a message crossed the channel and Dart's answer came back would be said over
  the call. The voice for the host's language is looked up off the main thread, Dart chooses the
  fallback language, and the native side reports what became of each sentence, spoken,
  interrupted, unavailable in that language or failed, with the failure it met: on iOS, what the
  audio session said where it refused to become active for the sentence, which it does to an app
  in the background that declares no `audio` mode and while a call holds the audio; on Android, a
  request for the audio focus the system refused (`AUDIOFOCUS_REQUEST_FAILED`), and an engine that
  did not start, its `TextToSpeech` reporting a status other than `SUCCESS`, which `prepare`
  answers too, once the engine reports. A sentence whose audio was refused is said all the same,
  over other apps' audio or unheard, and the voice tells the refusal to its `onError`; a sentence
  said to an engine that did not start settles as failed. `close()` shuts the speech engine down,
  and the app that made the voice closes it.

  | `SpeechExceptionKind` | When | iOS | Android |
  | --- | --- | --- | --- |
  | `engineUnavailable` | the platform's speech engine did not start, so the voice says nothing | never: `AVSpeechSynthesizer` always starts | `TextToSpeech`'s start reports a status other than `SUCCESS`, or no engine is bound |
  | `audioRefused` | the platform refused the audio a sentence is said in, which is said all the same | `AVAudioSession.setActive(true)` threw | the audio-focus request was refused |
- **Permission prompts are the host's.** The plugin never asks for location access: the
  Info.plist's purpose strings and the Android manifest's location permissions are app-level
  decisions with review consequences only the host can own, so the plugin's manifest declares no
  location permission, only the `<queries>` entry Android's text-to-speech service needs. A source
  reads the permission the host already holds, again whenever the app resumes, and on
  `recheckPermission()`.
- **Background location is the host's explicit choice.** `DeviceLocationSource(backgroundUpdates:
  true)` asks the reader to keep reading with the screen off, which the native side does only where
  the app declares the background location mode, and refuses where it does not, since the platform
  would end the app: the source tells its `onError` a `LocationException` of kind
  `backgroundUndeclared` as it starts, and the fixes go on while the app is in use. A voice heard
  with the screen off needs the audio too, which iOS refuses an app in the background that declares
  no `audio` under `UIBackgroundModes`: where background updates are asked for and the app declares
  no `audio`, whether it declares `location` or not, the native side says so, and the source tells
  a `LocationException` of kind `audioUndeclared`, after `backgroundUndeclared` where both are
  missing, as `sdk-swift`'s and `sdk-kotlin`'s do; an app that says nothing aloud needs no `audio`
  mode and may let it pass. Android has no such mode, and never tells it. The plugin turns on no
  foreground service of its own.
- **A failure of the reader is told to `onError` alone, and the reader reads on.** Each is a
  `LocationException`, its `kind` a `LocationExceptionKind`, an open vocabulary spelled as
  `sdk-kotlin`'s `LocationException.Kind`: `noProvider`, a device with no satellite positioning,
  on Android; `permissionRevoked`, location access that went, on Android between the reader's
  check and its request and on iOS as the location services refuse it while they read
  (`kCLErrorDenied`) and are on, Kotlin's kind for the same situation, asked again at the next
  recheck; `providerDisabled`, the device's location turned off, on Android told once each time it
  goes off, the fixes resuming once it is on, and on iOS where the location services are off as the
  reader starts or as they refuse access, which they read off the main thread, where Apple asks
  that `locationServicesEnabled()` be read, told once until a fix or a later check finds them on.
  That once is the native side's on both platforms, as `sdk-swift`'s and `sdk-kotlin`'s readers
  hold it: the platform repeats the same word, Android's `onProviderDisabled` for each provider it
  turns off and iOS's `kCLErrorDenied` for each attempt Core Location makes while the services are
  off, and only the native reader sees the fix or the check that ends the stretch, so it tells the
  stretch once rather than send Dart a stream of repeats with nothing to tell them apart; and
  `platformFailed`, each other error iOS's location
  services report through `didFailWithError`, its domain, code and description in `detail`. A
  position iOS cannot fix yet, `kCLErrorLocationUnknown`, indoors, is never told: Core Location
  keeps trying, and Apple's documentation says to ignore it. The native side names it in the
  channel's words, `locationUnknown`, and Dart lets it pass, as `sdk-swift`'s source does. A fix
  Core Location marks invalid, by a negative horizontal accuracy, is sent as it came, its accuracy
  negative, and `PlatformLocation` drops it under test, so the native side filters no fix; Android
  marks no fix so, and sends one stating no accuracy with none. A failure of the channel itself
  reaches `onError` as the `PlatformException` it raised.

  | `LocationExceptionKind` | When | iOS | Android |
  | --- | --- | --- | --- |
  | `noProvider` | the device holds no location provider | never: Core Location always has one | no satellite positioning and no network provider |
  | `providerDisabled` | location services are switched off | `CLLocationManager.locationServicesEnabled()` false as the reader starts, or `kCLErrorDenied` while it is | the provider is disabled |
  | `permissionRevoked` | permission withdrawn while reading | `kCLErrorDenied` while location services are on | a `SecurityException`, or a revocation |
  | `platformFailed` | any other platform failure | any other `CLError`, in `detail` | |
  | `backgroundUndeclared` | background updates asked for, and the app declares no background location | no `location` under `UIBackgroundModes` | neither `ACCESS_BACKGROUND_LOCATION` nor a foreground service of type `location` |
  | `audioUndeclared` | background updates asked for, and no `audio` under `UIBackgroundModes`, so a voice is not heard with the screen off | the Info.plist's check | never |

- **A failure with no `onError` is dropped, and a debug build writes it once.** Where the app gave
  `DeviceLocationSource` or `SpeechNavigationVoice` no `onError`, every failure each would tell, a
  `LocationException`, a `SpeechException` or a channel's `PlatformException`, is dropped, with no
  error in the zone, no throw and no crash, as `sdk-swift` and `sdk-kotlin` drop theirs, and a
  change of location access still shows in `subscribe()`. A debug build, `kDebugMode`, also writes
  each failure dropped once to the console through `debugPrint`, as `sdk-swift` prints it under
  `#if DEBUG` and `sdk-kotlin` logs it where the app is debuggable, so a developer who forgot
  `onError` sees what the app missed; a profile or release build writes nothing. It is the one
  write to a consumer's output this SDK makes, and the language gate exempts that one call, with
  its sentence (§7).
- **No navigation UI ships here.** The screen is `mountaya_elements_flutter` rendering the
  navigation state, or the host's own.

### The map

**`MapEngine` is the map's state and its machine, and the app owns it.** It takes the app's
`Mountaya`, because it needs the Tile API's catalogue and the credentials to fetch tiles with, and
renders through a surface: the live renderer under `MapView`, or `ScriptedMapSurface`, which draws a
map nowhere and records what it was asked, for an app's tests and for the `map.*` runners. The
host's `State` creates the engine and closes it in `dispose`, and hands it to
`MapView(engine: map)`, as a SwiftUI host holds its engine in `@State` and a Compose host in
`remember`. A client whose credential is a secret key, or whose session token is a function (§11),
is refused with `ConfigurationException` when the engine is built, before the map makes any
request, and never during a widget's `build`, where a throw is a red screen. Under
`flutter test`, where no platform view exists, `MapView` draws on the scripted surface.

**What the engine does is the `map` layer, proven through it.** Its commands draw itineraries,
collections, zones and specifications by id or by name, each withdrawn through its `AbortSignal`
(`map.slots.latest-request`); switch a terrain's base map with the content drawn again on it
(`map.basemap.*`); draw overlays and enrichments from the layers catalogue, show and hide layers and
concepts (`map.layers.*`, `map.overlays.composition`); draw the classic overlay the server stamps for
the instant pinned, `setInstant` and `instant` (`map.overlays.instant`); draw Data API results, each asked from its
input, `addDirections(input)`, or drawn from an answer handed over, `addDirectionsResult(result)`,
which holds no input to ask again with and so refuses an edit asking again (`noInput`), as both
native SDKs overload one name on the two (§5), and three geometry slots (`map.analysis.*`,
`map.geometry.*`); move the camera by `jump`, `ease` and `fly`, frame a box by `fitBounds` on the
contract's own fit, step by `zoomIn`, `zoomOut` and `resetNorth`, and frame the device's position by
`locate`, which never asks for location access (`map.camera.*`); answer point queries as
`QueriedFeature` (`map.query.*`), at once by `featuresAt` and the three queries beside it, and read
from the renderer at any point by `queryFeaturesAt`; tell taps, long taps, the features under a tap
or a hovering pointer, refusals of access and their end, failed requests and the layers catalogue
through `events` (`map.events.*`), each a `MapEvent` of the words all three SDKs share,
`MapEventTap`, `MapEventLongTap`, `MapEventFeatureTap`, `MapEventFeatureHover`, `MapEventFailure`,
`MapEventLayersChange`, `MapEventAccessRefused` and `MapEventAccessRestored`; list what the map
credits, Mountaya first, through `credits` (`map.style.attribution`); and pin markers carrying a
glyph (`map.marker.*`), the search's highlight (`setSearchHighlight`,
`map.search.result-highlight`), drawn in the `accent` a caller hands it, `SearchControl` handing the
scope's under the scheme in force, and in the standard tokens' light accent where a caller hands
none, as in both native SDKs, since the engine reads no scope, a data element's cursor
(`showCursorMarker`, `map.profile.cursor-marker`) and the leg it points at (`writeLegEmphasis`,
`map.profile.emphasis`).
A patch records the members it states the way a three-state request property does (§3), so a member
never set leaves the held one as it is, distinct from a member set to `null`, `false`, zero or the
empty string (`map.engine.patch`), and the edit's magnet measures through the renderer's projection
in logical pixels (`map.edit.snap`). `zoomIn`, `zoomOut`, `resetNorth` and `locate` take no
duration, as in both native SDKs: a camera move a control starts, those four and the ease into a
specification's zooms, lands at once where the reader turned animations off, which `MapView` and the
controls tell the engine through a flag the package keeps to itself, as `sdk-swift`'s engine reads
`reducesMotion` (Widgets, below).

**An overlay the server stamps is asked for the instant pinned, and its source is built again.** The
map draws the classic overlay whose `capabilities.server.timestamp` is true for the instant
`setInstant` pinned last, each address of its sources stamped by Geo's `timestampedSources`
(`geo.layers.tile-timestamp`), through the catalogue the overlay was found in; an overlay drawn later
is stamped as it is drawn, a base-map switch draws the addresses asked for, since `MapState` holds
them, and with none pinned the manifest's own addresses are drawn, which the Tile API answers for
the moment each tile arrives, so a device whose clock runs fast or slow still draws the present
(`map.overlays.instant`). MapLibre Native fixes a source's addresses as it builds it, and
`maplibre_gl` has no call that swaps a tiled source's addresses, so the renderer takes off the
layers drawing from a source whose addresses changed, builds the source again, and adds each layer
back where it stood, beneath the one above it; the engine's own layers stand where they stood
throughout. An enrichment and a classic overlay the server does not stamp are never stamped, and a
stamped tile refused is told at the address it was asked at, as any request of the map's own is.

**A refusal is a `MapException` of a `MapExceptionKind`, the native SDKs' kinds.** What a command
names that is not there is told apart by what it is, `layerNotFound`, `terrainNotFound`,
`markerNotFound`, `overlayNotFound` and `analysisNotFound`, as `sdk-swift`'s `MapError.Kind` and
`sdk-kotlin`'s `MapException.Kind` name them, each carrying the contract's spelling, `not-found`, as
its `id`, so a runner and a host reading `id` read the fixtures' word. A zoom window a camera cannot
be held to is `zoomBoundsRefused`, as both name it after `setZoomBounds`, its `id` the fixtures'
`window-refused`, and a pan lock that encloses no area is `maxBoundsRefused`
(`geo.camera.max-bounds-refusal`). The set is open, as both native SDKs' kinds are: an extension
type over the kind's name, a `switch` over it ending in a default arm, and a kind this build does
not know spelled from its name. A query the map gave up on completes with
`MapExceptionKind.cancelled`, the reason the engine aborts its `AbortSignal` with, where the native
SDKs throw their platform's cancellation, which Dart has none of.

**MapLibre Native is the sole renderer core.** A widget that draws a map draws on `maplibre_gl`'s
`MapLibreMap`, which is MapLibre Native on Android and iOS, and no package links a platform map
framework or a second map engine beside it, because a second renderer is a second copy of every
style and layer rule the contract states once. `maplibre_gl` is reached from `renderer/` alone,
which turns the engine's state into the controller's calls.

**One layer registry.** Every layer a widget adds to a map goes through one registry that reads
`geo.layers.order`, so a layer's rank is the contract's and never the order in which code happened
to add it. `maplibre_gl` keeps its calls in order without each being awaited, so the registry sends
a frame's changes together and awaits them once per frame, rather than a round trip per layer. A
frame compares the engine's layers with those the style holds only where they changed: `MapState`
keeps, from one state to the next, the very list of every part a change did not replace, so a frame
whose state holds the list of layers the last frame drew, and rebuilds no source, reads none of
them, which a camera's or a cursor's frame never does, and a frame that does compare them finds each
by its id rather than by a walk of the others, a test holding both.

**The map's requests are given their headers by MapLibre's own request hook, and the credential
goes to Mountaya's hosts alone.** MapLibre fetches styles, tiles, glyphs and sprites for itself,
from Mountaya's hosts and from others a style names, and a credential sent to another host is a
credential leaked. `maplibre_gl` reaches no hook per request, and on Android each of its HTTP
settings builds and installs MapLibre's one `OkHttpClient` again, so the elements package's native
side holds MapLibre's one request hook for the process, as both native SDKs do. On Android it is two
interceptors, ahead of the app's own, on a client built from the app's `OkHttpClient` where the app
hands one to `MountayaElementsPlugin.okHttpClient`, as `sdk-kotlin`'s `MapView(okHttpClient:)`
takes one, and from MapLibre's own defaults otherwise, twenty requests to one host at a time; it
is installed in MapLibre's one slot, `HttpRequestUtil.setOkHttpClient`, each time a map first holds
the hook, which puts it back where a `maplibre_gl` HTTP setting took it off, and as the last map
lets go MapLibre is given back the client the hook was built on, its own default where the app
handed none. On iOS it is the delegate of `MLNNetworkConfiguration`, which MapLibre holds weakly, so
the hook keeps itself: the delegate MapLibre held before the first map is kept, every call is handed
to it first, and it is given back as the last map lets go. A session it answers stands in place of
the hook's own, and MapLibre's requests then leave where the hook sees none of their redirects, so
the hook signs none of them while it does: a credential it set would follow any redirect (§11). A
delegate that took the hook's place while maps are live is the one the hook hands its calls to once
a map takes the slot back, and a call such a delegate hands back to the hook is answered by the hook
alone, so the two never recurse. As the last map lets go, no rule is applied any more, so the
credential never outlives the last map; the session the hook answers is kept for the process and
never invalidated as a map lets go, since MapLibre may be creating a task on it on a thread of its
own, and is made again only as MapLibre asks for one with another session configuration, the
requests already on their way finishing on the one they left on. The hook applies rules Dart hands
it, each a pattern and the headers a request whose address it finds is given, in order, a later
rule's header set over an earlier one's. A redirect is held to the rules at its own address: on
Android the rules apply as each request goes out on the network, a redirect's included, and on iOS
MapLibre sends its requests through a session the hook answers (`sessionForNetworkConfiguration:`),
whose task delegate takes off a redirect exactly the headers the hook set on the request it follows,
recorded on that request as it was signed, each given back the value MapLibre gave it, and every
credential header, `X-API-Key`, `X-Session-Token`, `X-Share-Token`, `Cookie` and `Authorization`,
where the redirect leads to another origin, then sets those of the rules at the redirect's own
address, so a credential never follows a redirect to another host, whatever the rules hold as the
redirect arrives: after the last map let go, after a visitor's cookie was cleared or a refused token
fell back to the key. The first rule of each map is its client's: the requests to the Tile API
origin the client is configured with (`^`, the origin and its path escaped, then the end or a `/`,
`?` or `#`, so a host that merely begins with the origin's name never matches) are given the
client's credential, its language and `X-Mountaya-Client`, the headers it falls back to while what
the client read is refused included: the key alone while a session token is, and the share token
alone while a visitor's `Cookie` is; while a read of the credential throws, the rule blocks every
request it finds instead (below). The app's own rules follow it (below). The URL a map fetches is
one of the model's `templates` (§3).

- **The first request carries the credential.** A controller exists only once the map is created,
  after its first style request has left, so `MapView` creates the map on an empty inline style,
  which fetches nothing, hands the hook its rules and waits for the native side to hold them, then
  sets the style the engine asks for. The native side installs the hook as each map first holds it,
  so before that map's first request.
- **The rules are values, handed over again at every change.** The hook cannot call Dart for each
  request, since a platform channel answers later and MapLibre's loader does not wait, so the
  elements package reads the client's headers and hands the hook its rules again only where they
  changed: whenever the client's `mapHeaderChanges` tells of a change, as each style is asked for,
  the style asked for once the hook holds what changed, and once a batch where the Tile API's
  origin refuses a request with a 401 or a 403. Each handover carries a number for the client's
  headers it gives, the credential among them, which moves on only as those headers change, and the
  hook reports beside each answer the map whose rules gave the request its headers and the number
  they gave them under: on Android those of the rules its last hop went out on the network under,
  and on iOS those of the rules `willSendRequest:` or the last redirect applied, the hook keeping
  them, with the address MapLibre asked for, for at most 1,024 requests awaiting an answer, the
  oldest forgotten first where a request MapLibre withdrew never answers. The requests MapLibre
  sends between a change of the client's headers and the handover that follows it leave under the
  old ones, and their answers arrive over many frames, so a refusal of a request that left under
  headers its map's rules no longer give is not told, in whichever batch it arrives. That is judged
  by the map that signed the request, and never by the one that hears it: each map numbers its
  client's headers apart, and a request is given the headers of the map shown last whose rules find
  its address (below), so with two maps on one client the later one's rules sign the earlier one's
  tiles and its style too. The Dart side of the hook keeps the number each map's rules give now, and
  for a map that let go of the hook the number its rules gave last, and judges each answer once for
  every map that hears it: stale where the number its request left under is not the signer's now. An
  answer whose signer it does not know, one another Flutter engine's map signed or none did, is
  judged by no number. Where a batch's read moves the number of the client's headers on, the
  refusals of the batch at the Tile API's origin were of a credential the map no longer sends too:
  the hook is handed the new one, they are not told, and a style refused so is asked for again, once
  an ask; refused so again, it is told to nobody, the wait for it ended and the base map shown given
  back. A read that finds the same headers moves nothing, a handover sent again after one that
  failed included; then a refusal of a request that left under the headers held now, or under no
  number the hook reports, stands and is told. A token is refreshed before its expiry, so a tile
  request that leaves between a refresh and the next handover still carries a token the API accepts.
  A session token a function answers has no request at which the map could read it, which is why
  `MapEngine` refuses such a client (above).
- **A credential the map attaches is held to the client's checks before the map makes any request.**
  An empty key, a wrong prefix and a character no header carries are refused as the client is built,
  before any engine holds it. A secret key, which authenticates no route a map fetches, is refused
  as the engine is built: a Flutter build has no symbol for one (§4), so a map meets one only past
  that barrier, and `MapEngine` takes a publishable key or a share token and refuses every other
  credential, as both native SDKs refuse a secret key a map would send. Every token the session
  engine reports is checked before it is handed over. A refused one is never handed over: the rules
  are handed over again without it, so the map's requests carry the key alone until a token passes,
  and none carries a credential the client would not send (`sdk/SPEC.md` §1). A visitor's `Cookie`
  no header carries is never handed over either: the share token goes alone until a cookie passes. A
  read of the client's credential that throws, an app's cookie source or session source among them,
  blocks every request the map makes to the Tile API until a read answers: the client's rule is
  handed over as one that blocks, the hook sends no request it finds, failing it before it touches
  the network (an `IOException` ahead of OkHttp's connection on Android, and on iOS a URL protocol
  first in the hook's own session that fails it), and the map tells each as `MapEventFailure`
  carrying what the read threw as its `cause`, never as a refusal, as `sdk/SPEC.md` §1 has a map
  tell a read that throws.
- **A request the client claims carries `Accept-Language`**, the client's language or `*`.
- **The app's own rules are declarative.** `MapEngine(requestRules:)` takes `MapRequestRule`s, each
  a `RegExp` and the headers a request whose address it finds is given, the Dart form of the natives'
  `transformRequest`: the hook cannot call a Dart function for each tile, so a rule is a value it
  applies on the platform's side. The rules follow the client's, so a header one sets stands over
  the client's, as a header `transformRequest` sets does. A rule's pattern is read by the platform's
  regular expressions, Java's on Android and ICU's on iOS, its flags handed over inline, one the
  platform cannot read finding nothing; a header the platform cannot send is left off; the rules are
  fixed for the engine's life; and no rule rewrites an address, which `transformRequest` can (§11).
- **Every live map holds the hook.** MapLibre's slot is the process's, so every map an app shows,
  in every Flutter engine of the process, holds the hook under a number of its own with its own
  rules, its client's rule anchored to its own client's Tile API origin. A request is given the
  headers of the map that held the hook last among those one of whose rules finds its address, so
  the credentials of two maps never mix: two maps on two origins each send their own, and two maps
  on one origin send the credential of the map shown last (§11). An answer is told to every live
  map that claims its address: one that starts with the text before the first `{` of one of the
  tile templates of the map's engine's sources, or that lies under the directory of its style,
  the style's address cut before its query and its fragment, then up to and including the last
  `/` of its path, where a terrain of the Tile API's holds its style, its TileJSON, its tiles, its
  sprites and its glyphs; a style whose address holds no path claims nothing by its directory, as
  in both native SDKs. An answer no map claims is told to the one live map where one alone is
  live, and is dropped where several are (§11). As the last map lets go no map holds a rule, so no
  request MapLibre makes from then on is given a credential. A Dart side starting afresh, after a
  hot restart, first has the native side let go of the maps the one before it held.
- **An answer is matched outside the hook's lock.** Every answer of 200 to 299 MapLibre receives, a
  base map's tiles included, is read against the patterns each map asked to hear, on the maps as
  they stand as it arrives and with no lock held, so a burst of tiles on MapLibre's threads never
  waits on a lock for another thread's regular expressions; the lock is taken to hand the answer on
  alone. Where a map held or let go of the hook in between, the answer is matched again under the
  lock, on the maps holding it then, so it goes to the engines it would have gone to had it been
  matched there: a list swapped whole and compared by identity on Android, and a count of the
  changes made to it on iOS. A test on the JVM holds both: another thread takes the lock while an
  answer is matched, and a map let go and another held between the match and the handing on
  decide where the answer goes.
- **An app sets none of `maplibre_gl`'s HTTP settings.** On Android `setHttpHeaders`,
  `setCustomHeaders` and the request limits each build and install a client of `maplibre_gl`'s own,
  which takes the hook off until a map next first holds it, so an app hands its headers to
  `requestRules` instead, and a client of its own, its proxy, its certificate pinning, its cache and
  its timeouts, to `MountayaElementsPlugin.okHttpClient` from its `MainActivity` or its
  `Application`, before the first map shows. On iOS `maplibre_gl` sends the headers set through it
  by a protocol class on MapLibre's session configuration, a slot apart from the delegate, which
  the elements package leaves unused and the hook's own session is built with; an app's own
  network delegate, set before the first map shows, is kept and handed every call first. An app
  that pins certificates, caches or times out MapLibre's requests sets MapLibre's
  `sessionConfiguration`, which the hook's session is built with, rather than answering a session
  of its own, which leaves the map's requests unsigned (§11).

**The elements package's native side reads the device's geolocation for the map**,
`DeviceGeolocation` (below), and holds MapLibre's request hook (above). The hook compiles against
MapLibre's HTTP API and ships no MapLibre of its own: on Android it is compiled against one MapLibre
artifact and OkHttp and links neither, so it runs on whichever renderer artifact `maplibre_gl`'s
`maplibre_gl.renderer` property picks, each holding the same HTTP API, and on iOS it depends on
MapLibre, in both the podspec and the Swift package, over the range `maplibre_gl`'s exact pin lies
in, so an app links one MapLibre. Its code reads the platform and decides nothing the channel could
carry: it applies the rules Dart hands it and reports raw answers, an address, a status and the
number of the client's headers the request left under, and the one member Dart needs from a
TileJSON's body, its credit, since no body crosses the channel (Credits, below). Every other
decision, which credential a request carries, which source a failure belongs to and what an answer
means, is Dart's.

**The native side also opens a link**, through one host call of the plugin's channel, `openUrl`: a
view intent on Android and `UIApplication.open` on iOS, as both native SDKs open a credit's link.
It answers whether an app took the address and decides nothing about it: Dart has read the address,
a web address for a credit and a web, phone or email address for a place's card, and chosen to open
it. Where no native side answers, as under `flutter test`, nothing opens and nothing is thrown.

**The native side also reads the device's time zone**, the one fact of the reader's clock Dart
cannot reach. `formatDateTime` takes the zone an instant is written in as an argument (§8), and a
`DateTime` knows UTC and an offset, never the IANA name of the zone the device keeps, so an app
writing a cut-off or a departure in the reader's own time needs that name from the platform. The
elements package publishes `deviceTimeZone()`, beside the device's language it already reads in
`seams/`, over one host call of the plugin's channel, `readTimeZone`: `TimeZone.current.identifier`
on iOS and `TimeZone.getDefault().id` on Android, the platforms' own reads, which `sdk-swift` and
`sdk-kotlin` leave to the app in one line each. It answers the name the platform reports, read
afresh each time it is asked, since a traveller crosses zones and the device moves its clock with
them, and `null` where the platform names no zone or no native side answers, as under `flutter
test`, where an app writes no moment, as `MapView`'s readout and Trail write none, never one in a
zone of the app's own, in UTC or as ISO 8601 writes it; it decides nothing, and `formatDateTime`
reads a link the tz database keeps as the zone it names (`geo.timezone.viewport`). A test states the
zone through `withDeviceTimeZone`, in a zone, as `withDeviceLanguage` states the language, and an
app's test may too, since an app's own widgets read the zone through it, so no test reads the
machine's. The elements package owns it because it already owns a channel and the rest of the
reader's locale; a navigation app with no map reads the zone its own way.

**What a live map reports is what MapLibre Native reports through `maplibre_gl` and through the
request hook.** The `map.*` runners prove `MapEngine` over the scripted surface, where every report
the contract names is made. On a live map, `MapView`'s renderer, `MapLibreSurface`, does what
`maplibre_gl` at the range §10 pins and the hook allow:

- **Failed requests and refusals of access.** The hook reports, at most once a frame and in the
  order it heard them, each answer of 400 or more, with its address and its status, and each request
  that reached no answer, a connection that failed or a device offline, with no status, each at the
  address MapLibre asked for, whatever redirect it followed, since it is that address which lies
  under a source's tile templates or names the style asked for (`sdk/SPEC.md` §15): on Android the
  application interceptor sees the request MapLibre made, and on iOS, where the answer and the
  failure's `NSURLErrorFailingURLErrorKey` name the address the last redirect led to, the hook keeps
  the address asked for beside each request, moving it with each redirect (above). A request
  MapLibre withdrew, a tile no longer wanted, is no answer and is never reported. The renderer tells
  each failure the map claims (above) to the engine as `requestFailed`, naming the source of the
  engine's own one of whose tile templates the address lies under, read by the template's text
  before its first `{`, as both native SDKs name it, and no source for a base map's tile, a style, a
  sprite or a glyph, and saying whether its request left under a credential the client no longer
  sends: a failure at the Tile API's origin that the hook judged stale, its number other than the
  one the map that signed it gives now, or that a batch whose read moved the credential holds
  (above). The engine's rules
  make each a refusal of access or an error, but for a 401 or a 403 of a request that left under a
  credential the client no longer sends, which they tell to nobody and which starts no standing
  (`map.events.access-refused`, `map.events.access-standing`); the engine answers which failure it
  gave up so, and the renderer asks again for a style refused so. A storm of refused tiles is one
  message a frame and one refusal told for each tile, and no more. `ScriptedMapSurface.failRequest`
  makes the same report, `superseded`, so the `map.*` runners prove the rule the live map applies,
  and the renderer's tests prove how it reads the credential.
- **A tile loaded.** `maplibre_gl` shares no native map view, so MapLibre's tile events are out of
  reach, and the renderer reads a tile received in their place: the hook reports each answer of
  200 to 299, or 304, which keeps the tile MapLibre holds, to an address under the tile templates
  of the engine's own sources, on any host, each handed over as the template's text before its
  first `{`, escaped and anchored, and handed over again as the sources change, so a base map's
  tile never crosses the channel. An answer to a tile of a source of the engine's own is told as
  `tileLoaded`, once a batch for each source, which ends that source's refusal
  (`map.events.access-standing`). It is an approximation: a tile received is not yet parsed, and
  one MapLibre takes from its own cache without asking again is no answer at all.
- **A style that did not arrive.** A failure the hook reports at the address of the style asked
  for last, an offline one on iOS included, is told as `styleFailed` beside the failure, which
  gives the map back the base map shown (`map.basemap.replay`), as `sdk-swift` gives it back from
  `mapViewDidFailLoadingMap`. A style that has not loaded thirty seconds after it was asked for,
  past both platforms' own connection timeouts, is told as a failure at its address with no status
  and given back the same way, which covers a document that arrives and does not parse, a failure
  no request reports. A failure reported at the style's address ends that wait, and `styleFailed`
  tells nothing of its own, so a style refused with a 401, a 402 or a 403 is told once, as a
  refusal, and never also as an error (`map.events.access-refused`); `maplibre_gl` hands Dart no
  style-load failure of MapLibre's, so none is told beside the hook's.
- **A style that loaded.** `maplibre_gl` tells that a style loaded without naming it, and may tell
  it late, on iOS a turn of the main queue after MapLibre's `didFinishLoadingStyle`, so a reader
  tapping through base maps can have the load of one told once the map was handed the next. A load
  is told to the engine (`styleLoaded`) only where the map, asked after it was handed the style
  asked for last, holds a style that finished loading, once each time it is handed a style, and
  while the engine still asks for that style. The asking is `getSourceIds`, which `maplibre_gl`
  refuses with `STYLE_NOT_READY` while MapLibre holds no loaded style, as it holds none from the
  moment it is handed a style until that one loads and after it failed (`mapView.style` on iOS,
  and on Android the style `maplibre_gl` drops as it sets one), and the platform answers the calls
  in the order they were made. A load of a style the map has since been handed a newer one for is
  therefore told to nobody, so the newer style keeps its wait and, refused, gives the map back the
  base map shown, never leaving it on a style that did not load; a style MapLibre reads from its
  cache, which no request answers, is told as it loads. The base map a failed style gives back was
  loaded before the failure, so its load answers nothing: a refusal of the switch stands as it
  loads again, and ends only as a style the map asks for loads or a tile of its source loads
  (`map.events.access-standing`).
- **Images.** It has no missing-image callback, so the renderer adds the marker sprites and stripe
  tiles whose id a layer writes or a GeoJSON feature the map draws holds before MapLibre asks, and
  reads the ids a symbol layer builds from a vector feature's properties off the features MapLibre
  loaded: once such a layer is drawn, and again once tiles of its source arrive, a burst read once
  after it pauses or as the map next comes to idle, and never at an idle that follows no tile.
- **GeometryCollections.** MapLibre on iOS, handed a feature whose geometry is a
  GeometryCollection as `maplibre_gl` hands it GeoJSON, throws an exception nothing catches and
  ends the app, and a segment's geometry is one (`ItinerarySegment.geojson`). The renderer hands
  every GeoJSON source, as it is added and as it changes, with each such feature laid out as one
  feature per geometry it holds, each with the feature's id and properties, which every platform
  draws as it draws the collection.
- **Credits.** Each source's credit is read from the style document `maplibre_gl` hands back as it
  loaded, and a source the style names by its TileJSON and credits no one is credited by the credit
  that TileJSON states, which the request hook reads from its answer of 200 to 299, a JSON object of
  up to 256 KiB, its type naming JSON or its body opening with `{`, holding a `tilejson` member and
  a non-empty string `attribution`, and tells every live map, whichever arrives first, the style or
  the TileJSON (`map.style.attribution`). The hook reads it natively because a body never crosses
  the channel: every answer MapLibre receives, its tiles included, would have to, so the hook hands
  Dart the one member it needs, and both native readers admit a body by the same rules, Android's
  held by its JVM tests. Mountaya's credit is listed once, and the credits
  are a set, in no order the contract holds. The credit button opens a sheet of what the engine
  credits, as both native SDKs' does,
  each credit read as the text its markup shows and opening its first link where that is a web
  address, so a credit never opens a script.
- **The pan lock holds what the screen shows.** `maplibre_gl`'s `cameraTargetBounds` holds the
  camera's target and never the screen, so the renderer narrows the lock by how far the screen
  reaches from the target on each side, read through MapLibre Native's projection at the camera's
  zoom, bearing and pitch (`panLockTargetBounds`), again as the camera moves, and raises the zoom
  window's floor to the zoom at which the screen fits within the lock (`panLockMinZoom`). That is
  what `sdk-swift` holds through MapLibre's `maximumScreenBounds` and `sdk-kotlin` through the
  target bounds it narrows at each move.
- **Hover.** A mouse, a trackpad or a stylus over the map is read through Flutter's `MouseRegion`;
  a finger never hovers, as in both native SDKs. The features under it are asked for only while the
  engine's `events()` has a listener, and `MapView` reads its own taps apart from `events()`, so a map
  no app listens to asks MapLibre nothing as a pointer hovers. They are read once a frame at most,
  as the frame after a move begins, at the move the frame ended on: a pointer moves many times a
  frame, and a move made while a read is out waits for the frame after that read lands, the frame
  `sdk/SPEC.md` §15 lets a renderer that answers what lies under a pointer later count as its own
  (`hover-hit-test`, `channel-queries`).
- **Queries.** `queryRenderedFeatures` answers asynchronously where the surface answers the engine
  synchronously, so the renderer reads the features under a tap, or a hover something listens for
  (Hover, above), before telling the gesture, and `featuresAt` answers at the last gesture told,
  while `queryFeaturesAt` asks the renderer at any point and answers once it has read. Each read
  asks only about the layers the engine's query names that can draw a feature, never a raster, a
  hillshade or a background, each alone as `sdk-kotlin` does, so each feature names its layer, with
  one query of them all first where several are, which asks no more where it finds nothing. A
  queried feature's id is read alike on both platforms.
- **Markers** are the renderer's own style layers, a GeoJSON source and a symbol layer of painted
  pins above everything the engine places, redrawn on each style.
- **The projection** is computed in Dart from the camera `maplibre_gl` last reported, MapLibre
  Native's Mercator at its field of view, since `toScreenLocation` answers asynchronously.

**A map reads its organization once per key and origin, and the read decides its watermark alone.**
`MapEngine.loadOrganization` reads the organization through `postOrganizationLookup`, the core's
`client.studio.organizations`, its client's publishable key in the body and no credential sent,
and every map of the process whose client holds that key and sends its Map Studio API requests to
the same origin shares the read, so a client pointed at a staging origin never shares an answer
with one pointed at production: a read in flight is waited on, an answer is kept, and a read that
fails, or reaches the transport's own budget, is kept by nobody (`map.organization.read`). A client
holding no publishable key, a share token among them, reads nothing: its `Future<Organization?>`
answers `null` and throws nothing, as `sdk-swift`'s and `sdk-kotlin`'s `loadOrganization` answer,
which the runner reads as the fixture's `no-key`, and its read stands at `noKey` from the map's
making; a closed map answers what it held, and refuses with `closed` where its client holds a key
and it held nothing, a load still waiting as it closed among them. The key is read before the
closed map is refused, as both native SDKs order the two and `sdk-swift`'s `CONTRACT-GAPS.md`
records for every SDK, so a closed map whose client holds no key answers `null` too, which the
fixture leaves open since none of its cases closes a map that holds no key. `MapEngine.organization` and `MapState.organization` hold the answer, and
`MapEngine.organizationRead`, the getter both native SDKs' engines publish, and
`MapState.organizationRead` where the read stands. While the read is out, the engine waits one
attempt's time budget for it, the transport's own for `postOrganizationLookup` as the map sends it,
the larger of the client's `timeout` and the operation's plus five seconds, 35 seconds unless the
client names another, which the client answers through a package-scoped read,
`ClientMapReads.organizationReadBudget`; past it with no answer the read is `timedOut`, and the map
draws its watermark while the read's further attempts go on, a later answer of white label taking
it away (`geo.organization.watermark`). The watermark follows the engine's read and no other.
`MapView` asks for it as it first draws the map, and again as it is handed another engine at the
same place in the tree, which it draws in place of the first, so a map's own runners, which draw on
the scripted surface with no view, send no read they did not script. The answer moves nothing else: the labels speak the engine's language, else the client's,
else the device's, and the base map is the terrain `setTerrain` names, else the catalogue's first,
in `MapEngine(terrainVariant:)`, light unless the host states dark.

**The watermark and the readout are the view's, over the engine's state.** `MapView` draws the
`Watermark` `organizationWatermark` answers from `MapState.organizationRead`, in the scope's
language, above the map's canvas and beneath its popups, clipped to the map so the drawing's margin
falls outside it, placed from the top-left corner of the map's safe area as the reader sees it, its
left and top physical whatever way the text runs, so a right-to-left layout keeps it at the visual
top left as `sdk/SPEC.md` §15's top-left corner says, a press opening its link
through the link opener. The safe area is the part of the map the device leaves visible: the
insets the operating system reports for its bars and the display, the status bar, the navigation
bar or home indicator, a notch or display cutout, read from the view's own `viewPadding`,
`View.of(context)`, never from an inherited `MediaQuery`, which a widget above the map can rewrite,
and never the on-screen keyboard, as `sdk-swift` reads the window's `safeAreaInsets` and
`sdk-kotlin` its system bars and display cutout. The keyboard neither adds to the safe area nor
shrinks it. `viewPadding` holds the bars and the cutout whatever stands over them, and
`FlutterView.padding` is never read, since `dart:ui` derives it as `viewPadding` less `viewInsets`,
never below none: a bar the keyboard covers would read as no inset while it stands, and the bottom
stacks, the credits, the lower panels and the readout's flip bounds would move as the keyboard
comes and goes. Nothing the SDK lays over the map moves for the keyboard. It is intersected with the
map's own rect in the window (`safeAreaIn`, built by `SafeAreaBuilder`), so a map drawn full bleed
outside a `SafeArea` shows the mark below the insets, and a map laid out below them, or inside a `SafeArea`, at
its own corner, while `MediaQuery.removePadding` above a full-bleed map moves nothing. The map's
place in the window is read once it is laid out and again after every frame drawn while it stands,
a post-frame callback that asks for no frame of its own, so a still screen costs nothing: a box
moves in the window with no layout of its own, a scroll view scrolling it, a sheet or a route
sliding it, a transform moving it, and a read only after a layout, a change of the window's metrics
or a route at rest would miss each of those. The safe area moves only where it changed. The view
tells its engine where it laid the map out in the window and its safe area, a package-scoped
`ShownMap` the `@internal` `MapEngine.shown` records and `shownMapChanges` tells, as `sdk-swift`'s
`MapEngine.shown(at:)` records it, and `null` as it lets the map go. Every part of the SDK's own
interface keeps to the safe area and clear of the frame (`watermarkFrame`): the control stack in
whichever corner the app puts it, its panels, the tapped marker's label, the readout and the
credits. The frame is the map's own: `MapControls`, which the app lays out over whatever box it
chooses, reads the map's rect and safe area from its engine into its own box (`MapSpaceBuilder`),
so a stack laid over more than the map, a header above it among it, stands in the map's corner,
keeps to the map's safe area and clears the mark where the map draws it, and the map's edge cuts
what cannot stand whole inside it; the stack's own box decides nothing while a view draws its map.
A stack given no map, or one whose map no view draws yet, and a `PanelControl` used on its own
outside any stack, which drives no map, hold the frame as a waiting read holds it, measured from
the top-left corner of the safe area of the space they are laid in: the stack's box, or the
overlay the lone control's panel opens in. The frame is held from the map's first draw, while the
read is waiting too, so nothing moves as the mark lands, and released only once the read answers
that the organization holds white label (Geo's `isWatermarkKeptClear`), so a white-label map gives
its corner back. `MapCorner`'s names are physical corners, as `sdk-swift`'s
`MapCorner.alignment(in:)` maps them: `topRight` is the visual top right in a right-to-left layout
too, so the default stack and the mark never share a corner, and every keep-clear computation works
in those physical coordinates. A stack stands its inset inside the safe area at its corner and, in
any corner, moves clear of the frame by the smallest move that keeps it inside, keeping the room
from it it keeps from the safe area's edges (`controlStackOrigin`), so a top-left stack starts below
the frame and a top-right one on a map too narrow for both stands below it too. A panel opens
beside its toggle inside the safe area, and one that would reach over the frame stands below it,
never beside it, offered the height under it. The tapped marker's label, the SDK's own interface
too, is drawn above the mark, as §15's order puts the map's popups above it, and never over it: it
stands 18 logical pixels past its pin toward the end its text runs to, centred on the pin's
height, keeps to the safe area, moved back inside at an edge, and is moved clear of the frame by
the same smallest move as the readout (`markerLabelOrigin`), and a marker whose point leaves the
map draws no label, never one held at the map's edge without its pin. It is written in the
`tooltip-fg` token on the `tooltip-bg` token, under the scheme in force, its corners rounded at 4
logical pixels, as `sdk-swift` and `sdk-kotlin` draw it. The readout's card stands with its top-left corner at the point, flipped to the
left of the point or above it where it would leave the safe area, then moved clear of the frame by
the smallest move (`readoutOrigin`, `clearOfFrame`). Where no place inside the map clears the frame,
the card, the label or the panel opens with its top at the frame's bottom and the map's edge cuts
it, a panel whenever less than one touch target stands under the frame: the mark is never covered.
The drawing is
`ArtworkDrawing`, which paints a `GlyphDrawing` from its path data, its gradients through
`dart:ui`'s `Gradient.linear`, its shadow as the silhouette under a Gaussian `MaskFilter.blur` of
its standard deviation, and its opacity as one layer, each path parsed once a drawing and nothing
painted again until the drawing, the tokens or the scheme change, so it costs no work a frame.
Nothing `MapView` or `MapEngine` takes hides it. A right-click or a long press opens the readout,
`MapState.readout`, a `MapReadout` holding the point pressed, the camera's zoom, the topmost point of
interest and zone the map drew there, their tile properties read as a `ReadoutPoi`, its category
the OpenMapTiles `subclass`, else its `class`, and a `ReadoutZone`, the band of the first feature of
the classic overlay's own layers stating a `minValue` or a `maxValue`, a layer drawn above it
stating none for it, and the terrain once read (`map.readout.open`). It holds too what that band
was read under as it opened, the classic overlay's slug and the layers catalogue that names it, so
the card names the overlay in the scope's language from the catalogue it holds. The band is read
once, as the readout opens, and a pin moved while it stands reads it no more, as both native SDKs
hold it; the moment beside it is the one the map shows (`sdk/SPEC.md` §15), read as the card is
drawn, Geo's `overlayInstant` of the map's pin, `MapState.instant`, which `setInstant` reports,
and `package:clock`'s reading, never held with the band: while a card is open its moment follows
the map's instant live and its band stays as it was read at the press, as `sdk-swift`'s and
`sdk-kotlin`'s cards hold it. The card reads nothing of the engine outside `MapState.readout`
and `MapState.instant`, which reach it through its builder, so a pin moved while the readout stands
moves its moment and leaves its band as it was read. At the detail
zoom the engine reads the elevation source the catalogue names, at its address `elevation.url`,
`getElevationTileJson`, its TileJSON's `encoding`, `maxzoom` and tile template, the first of its
`tiles`, and the catalogue's `elevation.tile_size`, kept for the catalogue held, then each tile
`elevationTilesAt` names at that template, `getElevationTile`, the reads leaving in its order, by
`x` then `y`, as `sdk-swift` reads them, all through the client's tile transport, a package-scoped
read beside `ClientMapReads.mapHeaderChanges`, `readMapAddress`, which calls the transport for an
address of the client's Tile API with the declaration every route a map fetches for itself states,
the credential the map draws its base map with, its retries, its budget and its error ladder, and
refuses an address outside the Tile API with `ConfigurationException` before any request. Each tile's bytes are decoded by the surface, `MapSurface.decodeImage`: `dart:ui`'s
`instantiateImageCodec` on the live map, the platform's own codec with no package added, and
`ScriptedMapSurface.decodeImage`, which reads the bytes as the pixels unless a test states a codec,
on the scripted one. A camera move and a tap close it, its tile reads withdrawn so an answer lands
nowhere: the application's move as its command is taken, `jump`, `ease`, `fly`, `fitBounds`, a
locate, a control's zoom and north reset and a zoom window that moves the camera; the reader's as
the gesture starts, which `maplibre_gl`'s `onCameraMoveStarted` tells; and any other once the
camera comes to rest at a pose other than the one held. `MapView(readout: false)` turns it off,
the press still told as `MapEventLongTap`. The view lays its rows out through `readoutRows`,
`ElementLayout.readoutWidth` wide, in the SDK's default units in the scope's language, the units
the preferences start at, the aspect in whole degrees beside its direction's word, `123° ·
South-East`, as `sdk-kotlin` writes it, its moments in the device's own time zone, never one an app
hands, and a copy through Flutter's `Clipboard`. The coordinates are written under their word with
the copy action beneath them, never beside them, its word in the `accent` token, and a zone's level
is written in its level's colour, its word alone with no mark beside it, as `sdk-swift`'s
`ReadoutCard` and `sdk-kotlin`'s `ReadoutPopup` draw both, while a slope stands beside a disc of
its colour on the ascent ramp, as the contract puts the slope beside its colour. Dart reads a zone's name only through the plugin,
`deviceTimeZone()`, which answers asynchronously, so the view keeps the last zone it read: it reads
it as it stands and afresh as each readout opens, since a traveller crosses zones, and hands the
card the zone it holds: none before the first read answers, and none where the device answers that
it names none, never UTC in its place. Where a moment cannot be written, because the card holds no
zone or `formatDateTime` holds no zone of that name, the row that would carry it is left out, as
`sdk-swift` and `sdk-kotlin` leave theirs out: the line under the band that writes the moment the
band is read for, the moment's own row with the room laid before it, and a zone's window, whole,
where either bound it states cannot be written. No moment is written in UTC, as ISO 8601 writes
it, or as an empty word, so no frame shows a moment in a zone that is not the device's. The card
is measured, then placed by
`readoutOrigin`: anchored at the point pressed, its top-left corner on it, held inside the map's
safe area on both axes, left of the point where it would pass its right edge and above it where it
would pass its bottom one, and, where it would then lay over the watermark's frame while the map
holds it, moved below the frame or right of it, whichever moves it least and stays inside the safe
area, else opened with its top at the frame's bottom, its height its own and the map's edge cutting
it. The view lays the card out in a `ClipRect` of the map's box, since a `Stack` cuts only a
positioned child that overflows it, so no part of the card is drawn past the map's edge, as
`sdk-kotlin`'s `clipToBounds` cuts its own and the stack's panels are cut (`_RectClip`). A zone's
`start_at` and `end_at`
are read from JSON numbers alone, cut to the second toward zero as `sdk-kotlin` reads them, a bound
written as text being none.

**The map's geolocation is native, and never asks.** `GeolocateControl` and `MapEngine.locate` read
a `Geolocation`: the standing permission, read without prompting when the control mounts
(`geo.controls.geolocate-state`), and one fix with its accuracy (`geo.camera.accuracy-bounds`),
approximate location reading as `denied`. `DeviceGeolocation` is the platform's, in the elements
package's native side as both native SDKs keep theirs in their elements unit, and
`InertGeolocation` answers that no location service exists, permission `denied`; an app with a location stack of its own hands it in with
`Geolocation.fromFunctions`. `DeviceGeolocation` answers a fix the platform made within
`locateMaxFixAge`, a minute, at once, and waits `locateFixWait`, ten seconds, for one it asked
for, the fixture's `maxFixAgeMs` and `fixWaitMs`: both are top-level constants beside `Geolocation`,
as both native SDKs publish them, so an app's own geolocation can answer by the same two. Both
native sides ask the platform for a fix to about a hundred meters, a city block, the precision a
locate frames its fix by (`geo.camera.accuracy-bounds`), so the two platforms differ on nothing a
map shows: iOS asks Core Location for `kCLLocationAccuracyHundredMeters`, and Android, from API 31,
asks the fused provider at `QUALITY_BALANCED_POWER_ACCURACY`, the network provider before API 31,
where the platform reads a request to the fused provider at a city's accuracy, each falling back on
the satellites' provider where it is off; a fix the platform already holds is the newest it holds,
Core Location's `location` and the newest last-known fix of Android's enabled providers. A fix
Core Location marks invalid, by a negative horizontal accuracy, is handed to Dart as it came, and
`DeviceGeolocation` reads it as no fix under test: a held one is asked for again, and the one a
request answers is refused as `unavailable`, since Core Location answers one request with one
fix. The precision and the providers asked are the native side's, admitted here with their reason: each
platform names its precision in words the other has no counterpart for, a desired accuracy on iOS
and a provider and a quality on Android, so a precision `requestReading` carried would be mapped
natively all the same, and this sentence holds both sides to the one precision instead.

**The zoom window is MapLibre Native's.** `map.camera.zoom-window` takes the renderer's limits as
inputs, and MapLibre Native draws nothing under 0 and builds a map with a ceiling of 25.5, so a
map's window runs from 0 to 25.5 through `minMaxZoomPreference`, as both native SDKs' does, which
`sdk/SPEC.md` §15 states as a renderer's own floor and ceiling rather than a divergence.

**The labels speak the client's language, else the device's.** A label language is REST's
`Language`, `MapEngine(labelLanguage:)`, `setLabelLanguage` and `MapState.labelLanguage` alike. A
map given no label language takes
the one its `Mountaya` sends as `Accept-Language`, so the labels on a map and the words the API
answers in are one language (`geo.style.label-language`). Where the client names none, it takes the
language the device's reader prefers first, as both native SDKs do: the first locale Flutter's
`PlatformDispatcher` reports, read through the elements package's `seams/` as the engine is built
and again as `setLabelLanguage(null)` asks, and read as a label language is, so a device that names
none, or names a language the tiles do not carry, labels in English. Under `flutter test` the
platform reports American English whatever the machine's own locale, so no `map.*` runner reads a
machine's language, and a test that needs another states it through that seam, in a zone, as the
clock seam is stated. The device's language labels the map and nothing else: the map's own requests
carry the client's `Accept-Language`, `*` where it names none, so a tile's answer follows the
client's configuration and never the device's.

**The escape hatch is `maplibre_gl`'s own controller.** `MapView`'s `onReady` hands back the
`MapLibreMapController`, so an app reaches what this SDK does not wrap without waiting for it.
`maplibre_gl` is a public dependency of the elements package for that reason and no other (§2).
The watermark is the view's, drawn over MapLibre's canvas, so a snapshot the controller takes
records the canvas without it, and an app that answers `postOrganizationLookup` through a
transport seam of its own, `Mountaya(httpClient:)`, answers the read the mark follows: `sdk/SPEC.md`
§7 leaves both outside what an SDK can tell from its own drawing or a real answer, and the README
says so where it says what the mark does.

### Widgets

**Every widget renders an engine's state, and the inventory is the native SDKs'.** The map,
`MapView`, and a glyph drawn on its own, `Glyph`. The controls `MapControls` floats in a corner:
`ZoomControl`, gated by the zoom window, `CompassControl`, `GeolocateControl`, which never asks for
location access, `PanelControl`, and `DownloadControl` and `DirectionsControl`, each handler
required. The panels a control opens, one at a time: `LayersPanel`, `PoiPanel` and
`PreferencesPanel`. The search box, `SearchControl`, over the map's visible area, which moves the
camera onto a pick and marks it, rendering the app's `SearchEngine` or, as both native SDKs' do,
one of its own asking the Data API through the `fetch` the app hands, else through the map's
client, its rows worded by the app's `wording`, whose units stand over `units` for a row's second
line, as `sdk-swift`'s and `sdk-kotlin`'s `SearchControl(wording:, fetch:)`. Its own engine starts
with an empty query and confined to the map's visible area, where a `SearchEngine` the app builds
starts unconfined, and the box closes the engine it built as it goes. Its `onError` is its own
engine's alone, as both native SDKs' is: the box hands that engine's `SearchConfiguration` a relay
to the handler it was drawn with last, so Geo's engine, which tells each failure of a branch's
request once, is the one place that rule is written, and an engine the app hands tells its failures
to its own configuration's `onError`, the list showing the failed branch's line either way: the
elements' word `search.error` beside `search.retry`, never the message the API wrote, which is
English whatever the reader's language and stays on the error (`geo.search.list-state`). Its
`query` and `isConfined` are controlled pairs, `onQueryChanged` and `onIsConfinedChanged` (§5), as
both native SDKs bind them: a value the app hands is told to the engine as the box mounts and on
each change, an edit or a toggle is told to the app and to the engine at once, and with neither
handed the box shows the engine's own. The data elements:
`ItineraryProfile`, `ItinerarySegmentTable` and `ItineraryWaypointTable`, which read an itinerary
by id through the app's `ItineraryResourceCache`, pin their cursor's marker and light the leg
pointed at on the map beside them, with `ItinerarySparkline` and `WaypointCard`. Each reads its
itinerary one of two ways, each a constructor of its own: the unnamed one takes the cache, the id
and the surface and reads them with an engine of its own, which it builds, asks again as the
question changes and closes as it goes, and `.engine` takes the app's `ItineraryResourceEngine`,
which it renders and never closes. Both native SDKs overload one initializer on the two, and Dart
has no overloading, so a second constructor stands in for the second form (§5) and an element
handed neither or both does not compile. The segment table
lights the row of a leg the map's pointer hovers as well, a collapsed group's row standing for each
of its members, and pins nothing for it; a row the app names, `highlighted`, is lit in place of the
one the hover would light (`map.profile.table-rows`).

- **One scope, `MountayaScope`**, as both native SDKs name it. An `InheritedWidget` the app places
  above the elements carries Geo's `ElementsScope`, the language and words the elements speak and
  the glyph sets they draw with, and the `ElementTokens` they paint with under the `ThemeScheme` in
  force; nested ones narrow the scope through `scopeOf`, and `MountayaScope.of(context)` falls back
  to the standard scope where none is placed. It carries no client and no engine.
- **Each widget takes its own `on*` handlers and its own `strings`**, so a host wires and localises
  one widget without configuring every other. A widget's words come from the scope unless its
  `strings` name others.
- **The layers panel is the map studio's.** `LayersPanel` draws `layersPanelSections` as the studio's
  panel does: the terrains as picture cards, the enrichments as switches, the classic overlays as
  picture cards behind a segmented control naming each category, which opens where the rule opens
  and holds the reader's pick in the panel's state for as long as it lives, and the time where the
  host offers it, `offersTime`. A card shows the picture `thumbnail` hands for its choice and slug,
  an `ImageProvider`, and its name alone where it hands none. `MapControls` takes the same
  `thumbnail` and `offersTime` and hands them to its layers toggle's panel, as both native SDKs'
  stacks do, so an app turns both on in one place. The time is a slider of its own
  painting, since no design system is imported (§7): the track `timeSliderWindow` lays out around
  `package:clock`'s `clock`, the zone's, read afresh each time the panel draws, so a host or a test
  that sets a clock moves the window and the panel holds no timer; ticks every day from
  `timeSliderTicks`, the days it labels carrying their words; a fill from the clock's reading to the
  thumb, which stands at `window.valueAt(selection.instant)`; a line above the track reading the
  thumb's moment through the locale services in the device's time zone, Geo's package-scoped
  `localeMomentText` over `package:intl`, then ` · `, then `timeSliderReadout`'s offset in its
  counted word; and a release through `timeSliderRelease` handed to `setInstant`. A tap, the end of
  a drag, an arrow key and an assistive technology's step each release, two steps a frame taking two
  stops. It reads as an adjustable value named by its heading, its readout as its value text, is the
  platform's touch target high, and wears the focus ring while the keyboard's focus stands on it, its
  ring's box mounted whether or not it draws, so a touch that flips the highlight never loses its
  gesture. A track of no instant holds it under `layers.timeUnavailable`. Its caption is
  `layers.timeHint`, then `layers.timeKeyboard` while Flutter's focus highlight is the traditional
  one, which a hardware keyboard's use turns on, then `layers.timeNote`. Each card and switch is kept
  by `PanelRowCache` (`panel-rows`).
- **Each control flag has a fixed default.** `MapControls`' flags are plain booleans, as
  `sdk/SPEC.md` §15 has Dart declare them: `bool zoom = true`, `compass = true`, `layers = true` and
  `preferences = true`, and `geolocate = false`, `pois = false` and `offersTime = false`, so a flag
  the app leaves out takes its default and one it states stands. Nothing is read from the
  organization: the preferences panel starts at the SDK's default units, `UnitPreferences`' own, in
  the scope's language where the app holds none, and the stack and the readout paint the scope's
  tokens.
- **A panel lays out as the embed's, over the map's safe area.** `PanelToggle` reads
  `panelLayoutOf` over the safe area the `ControlStack` around it names, beside the map's rect and
  the watermark's frame, each in the box the stack fills, which `MapControls` reads from the map's
  own view (`MapSpaceBuilder`) whatever box the app lays it out in, the box's rect read in the
  overlay the panel opens in through the toggle's place in it; where the toggle stands in no stack,
  over the overlay's own safe area, the window's insets met with the overlay's rect in the window,
  clear of the frame measured from its top-left corner, held as a waiting read holds it, since a
  lone `PanelControl` takes no map;
  the toggle's top in the safe area is the panel's top inset where the toggle stands in its upper
  half, a toggle in the lower half rising its panel inside it, a choice the renderer rule
  `panelLayoutBeside` makes under test rather than the toggle's `State`, and the panel, opened beside its
  toggle and held inside the safe area, is handed the layout as a `PanelFrame`: `PanelSurface` is
  its width, or the map's less the stack's room on a narrow map, capped at its height, under a
  title row, its control's word, that stays while the body scrolls; `LayersPanel` draws its cards `ElementLayout.panelLayerCardColumns`
  a row, each picture `pictureHeight` tall; and `PreferencesPanel` offers each option as a
  `PanelCard`, `ElementLayout.panelPreferenceCardColumns` a row. A panel that would reach over the
  watermark's frame stands below it, never to its right, offered the height under it, and where less
  than one touch target stands there, it opens whole with its top at the frame's bottom and the
  map's edge cuts it (`sdk/SPEC.md` §15).
- **A rebuild hands an engine nothing it already holds.** `MapControls` hands its layers selection
  the map only where the map or the layers toggle changed, as the native SDKs key their effect on
  the two, so a parent's rebuild never asks again for a catalogue whose read failed, and turning
  the toggle off hands it nothing, the reader's selection standing for when it comes back. A panel
  the app hands in `openPanel` is opened once the frame it arrives in is built and is not told back
  through `onOpenPanelChanged`, which hears the changes the stack makes alone.
- **Looks are the contract's tokens and the host's arguments, never a design system.** A widget
  paints with the tokens the scope carries, the markers' accent and the search highlight's among
  them, and takes the host's overrides as arguments; it never reads a Material theme (§7).
- **What a data element points at is the app's where it asks.** `onHover` on the profile and on
  both tables is handed the sample or the row pointed at, or `null` as it is let go, in place of the
  map's writes, as both native SDKs' links do; without it the cursor's marker and the leg's emphasis
  are written as above. Pointing where an element already points tells nothing again, and an
  element not `enabled` lets go and drives nothing. A row that goes while a hovering pointer stands
  over it, which tells no exit, lets go once the frame is built, so what its table lit on the map is
  taken down.
- **Pressed by touch and by a keyboard, at the platform's touch target.** Every control's button is
  48 density-independent pixels across on Android and 44 points on iOS (`touchTarget`), as
  `sdk-kotlin` and `sdk-swift` size theirs, and so are a panel's rows, a table's rows, the search
  box, its clear button, its retry and its rows; a chip drawn 32 logical pixels high has a hit area
  the touch target across. Every button, row, chip and link is focusable and pressed from a
  hardware keyboard by Enter or Space, a ring two logical pixels wide in the `focus-ring` token,
  under the scheme in force, standing around it while the keyboard's focus does, and never where a
  finger or a pointer gave it the focus (`TapTarget`).
- **A panel is a popup.** The panel a toggle opens, and the map's credits sheet, is read by
  assistive technologies as a route named for what opened it, what stands behind it left out of
  their reading while it is open (`BlockSemantics`), and their own gesture for leaving it closes
  it; it takes the keyboard's focus as it opens, closes on Escape and on the platform's back, and
  hands the focus it held back to what opened it (`PanelPopup`). It stands beside its toggle,
  toward the inside of the overlay it opens in, to the toggle's left where the toggle stands in the
  overlay's right half and to its right otherwise, top-aligned with it, and it never leaves that
  overlay: it is offered no more than the overlay's size, so its surface, `PanelSurface`, is at
  most 420 logical pixels tall, the height both native SDKs cap theirs at, and no taller than the
  overlay, its sections scrolling inside that height, and where it would pass an edge it moves back
  inside, so a panel opened low on a short window rises to end at its bottom. That is how
  `sdk-kotlin`'s `BesideAnchor` places its popup and how iOS keeps `sdk-swift`'s popover on screen;
  the toggle reads where it stands and how large the overlay is as the overlay lays it out
  (`OverlayPortal.overlayChildLayoutBuilder`). The back reaches it through an entry it holds in its
  route's own history, so one back closes the popup opened last and no other, before the screen
  beneath, and the app's own `PopScope` handlers are not told of it; a `PopScope` of the app's that
  refuses the pop still refuses it. While a popup stands the app tells the platform it handles the
  back, which Android's predictive back asks before it hands Flutter a back at all.
- **Motion and text follow the reader's settings.** A camera move a control starts, a zoom step, a
  reset of north, a locate and a search's pick, jumps where `MediaQuery.disableAnimationsOf` says
  the reader turned animations off: `MapView` tells the engine so as it builds, and each control as
  it is pressed, as `sdk-swift`'s view and controls set `reducesMotion`, and a move the app makes
  itself travels as it asks. The profile's distance scale and section chips grow with
  `MediaQuery.textScalerOf` rather than clipping.
- **Links open.** The credits' sheet and `WaypointCard` open an address through the plugin's
  `openUrl` (above), and a card hands it to the app's `onLinkTap` in its place where the app hands
  one.
- **A frame redraws only what changed.** The profile's chart is painted in layers: the curve,
  cached on the series it draws, the cursor, repainted through `repaint:` on the scrub alone, its
  card, and its labels, services and pins; every other part a scrub does not move, the distance
  scale, the band strip, the chips, the navigator and the stat strip where the card states the
  cursor, is a layer of its own too, so a scrub repaints the cursor and what reads it and nothing
  else, and the cursor is held in a listenable its readers read, never in the profile's state
  (`profile-cursor`, `scrub-root`); a scrub moves a small marker source on the map at most once a
  frame and never sends the itinerary's geometry again (`source-pushes`); parsed glyphs are cached,
  and a pin's image is drawn once per look (`pin-images`). A table's rows read what is pointed at
  themselves, so a hover or a tap draws again the rows whose state changed and no other, and no
  cell. A panel keeps the rows it drew (`PanelRowCache`), the layers panel its cards and switches
  too, a card kept with the picture the host hands for it, and hands back the widget it built for a
  row whose values are equal, its handlers reading the panel's widget and its last offer as they
  are called, so a redraw that changes no row draws none again, a release of the time slider
  among them (`panel-rows`), and the POI panel
  reads whether the zoom stands below its note's floor rather than the zoom, so it draws again as
  the comparison flips and never once per zoom frame (`zoom-threshold`). A sparkline
  paints on a layer of its own over one curve per series, which every row drawing that series
  shares (`SparklineCurve`), the profile's chart keeps its curve's paths and its scrub's columns for
  the series, its domain and its window (`ProfileCurve`), and the distance scale lays each name out
  once per text scale (`TextLayoutCache`). Each of these caches is an engine under the renderer's
  `engines/`, since what it keeps is a Flutter type, a `Path`, a `Widget` or a `TextPainter`, which
  no package below can hold. Widgets drawn over the map are grouped into few rectangles, since each one
  over a platform view costs an overlay on iOS.
- **No frame pays for the first date.** Geo decodes the time-zone database `formatDateTime` reads,
  about 431 KB, on its first call in a zone other than UTC, several frames' worth on a phone's UI
  isolate, and an app writes a cut-off and a place's `date` field through it as often as not. So
  the scope, `MountayaScope`, `WaypointCard` and `ItineraryProfile` have Geo's
  `prepareFormatDateTime` decode it on another isolate once the first frame one of them builds is
  drawn, once in the process, and nothing waits for it.
- **A widget's test runs on the host.** Every widget but the map's platform view renders under
  `flutter test` over Geo's engines and the scripted surface, so a consumer's widget test needs no
  device either.

## 9. Conformance

The conformance harness is a private package of the workspace under `tool/`, never published. It
loads `sdk/registry.yaml` from the sibling `../schemas` checkout, or from wherever
`MOUNTAYA_SCHEMAS_DIR` points, and runs each entry's fixture against this SDK through runners that
live in the tests of the package that owns the capability. **The registry is the port manifest, and
there is no other**: a list of what this SDK has ported, kept beside the registry, is a second
registry that disagrees with the first.

- **One test per case, named `"<id> · <case>"`**, so a failure names the capability and the case
  without opening the fixture. `MOUNTAYA_CONFORMANCE_ONLY` narrows a run to the ids it names.
- **Scoping is by layer.** Every `studio.*` entry is reported `scoped`, because §11 puts the studio
  out of scope, and it is reported rather than skipped: a skip is indistinguishable from a runner
  nobody wrote. One entry is scoped by id, `transport.browser.secret-key`, because this SDK
  publishes no browser target (§11). Nothing else is: `transport.browser.cookie-mode` is run (§4),
  and so is every `map.*` entry, since this SDK drives a renderer. A scope covers an entry whole and
  never a case of it, and a runner answers a case with a value or a refusal, never with a skip. Each
  scope is held to the bold opening of the §11 sentence that grants it, so a scope with no sentence
  fails the suite.
- **A runner for an id the registry dropped fails too**, since it proves a rule the contract does not
  declare.
- **An `api: true` entry runs through the public libraries** of its package, which proves a consumer
  can reach the capability. An `api: false` entry may import from `lib/src/`.
- **The negative gate.** A capability id outside the `map` layer that appears in a Flutter package
  fails the suite. A fixture-backed transport or geo rule reimplemented in a widget is exactly the
  drift the layer law exists to prevent, and it is invisible to every other gate here.
- **Floating point compares within the fixture's `tolerance`**, as `sdk/SPEC.md` §10 defines its
  three kinds, `absolute`, `relative` and `angular`, and exactly where none is stated. A kind the
  harness does not know fails the fixture, and the harness reads every fixture the registry names, a
  scoped one included, so a new kind is caught the day it lands. A Dart `double` is IEEE-754 binary64
  on every target, so the tolerances the fixtures state are the ones this SDK meets.
- **A number JSON cannot carry is decoded before a case runs.** `{ "$number": "NaN" }` and the two
  infinities become `double.nan`, `double.infinity` and `double.negativeInfinity`, and a number that
  is not finite agrees with itself alone under any tolerance.
- **A refusal names the class, never the message**, spelled as `sdk/SPEC.md` §3 spells it: the runner
  compares the name each class declares, never its Dart name (§4). A `map.*` refusal is named by the
  kebab-case kind the fixture states, which `MapEngine`'s errors declare as data the same way.
- **The contract's fixture conventions are read as `sdk/SPEC.md` §10 states them.** A map's
  observable is the MapLibre style-spec JSON the scripted surface recorded; an engine fixture is a
  script of `input.steps` run on the timer seam's virtual clock; an element fixture states the model
  a widget renders, compared on Geo's rule rather than on pixels; and a constant travels in the
  fixture, glyph names in the contract's glyph table, so a runner reads what it compares from the
  checkout and never from a copy here.
- **The interruptible-backoff fixture's abort signal needs no translation.** An abort before the call
  is a signal aborted before it, an abort during the wait is an abort during it, and the call settles
  with the signal's own reason (§4).
- **The locale is pinned per case.** The locale and unit-formatting runners build each formatter
  with the case's explicit locale and never read `Intl.defaultLocale`. A case `package:intl`'s data
  writes otherwise than the fixture is a failure of `geo.format.locale-services`, raised in
  `CONTRACT-GAPS.md`, never matched by assembling digits. A `dateTime` case names `dateLength`,
  `timeLength` or both, and the runner fails one naming neither, or a length outside each set,
  rather than read `formatDateTime`'s long date, which no case states.
- **No failure is expected.** The bar is the native SDKs': every capability `pass` but the 36 §11
  scopes. A runner that fails is a defect here or a defect in the contract, and is never left
  failing for a release.
- **The report** is `schemas/sdk/reports/dart.json`, carrying `capabilities`, `modelDigest`,
  `published`, `registryVersion` and `sdk`, as `sdk/SPEC.md` §11 shapes a report, `modelDigest`
  the digest of the files on disk as the suite ran, which the contract holds to its own and a
  check compares with the report written, with a `pass`, `fail` or `scoped` per capability, the shape
  `PARITY.md` is generated from, and under `published`, for every capability whose `dart` column is
  a list, the names of it the API baselines under `tool/api/` declare, in the registry's order, an
  empty list where they declare none, which `schemas` holds equal to the column. A report keyed on
  another registry version counts as no report at all. It is written on request, by
  `mise run conformance:report`, and by nothing else: a plain test run writes nothing into another
  repository. `MOUNTAYA_CONFORMANCE_REPORT=check` compares a run with the report already written
  instead, its published names included. Neither is done where the `modelDigest` the client's
  printed `schema_version.dart` names differs from the digest of the files on disk: the report
  names those files, and its ticks were earned by a surface printed from files of its own, so it is
  refused until `mise run generate` prints the surface again, as `sdk-kotlin` and `sdk-swift`
  refuse it. A capability passes only where every run of its fixture passes.
- **A runner whose fixture calls the admin unit lives in the unit's tests.** The unit depends on the
  core and never the reverse, so `transport.webhooks.verify-signature`'s runner and
  `transport.response.envelope`'s, whose cases call operations of the `admin` group and read their
  printed types, run in `mountaya_admin`'s `test/conformance/`; a runner that only names such an
  operation, declaring it from the model and calling it by that declaration, stays the core's. The
  client a transport runner scripts in place of the network, its fake time, the declarations it
  reads off the model, and the facts gate's and the round trips' readings of the model are the
  harness's, `package:mountaya_tool/transport_testing.dart`, written against the core's public
  library, so both packages' tests share one.
- **Where it runs, and how the runs make one report.** The client's, the admin unit's and Geo's
  runners run on the Dart VM, where the three pure packages build and test (§1). The `map` runners run under Flutter's
  test runner on the host, over `ScriptedMapSurface`: their rules name no renderer type, and the
  package depends on Flutter, so its tests are Flutter's. Each run writes its results beside it, and
  the harness merges the VM's and the host's into the one report, a capability passing only where
  every run that holds it passed. The plugins' native sides and the live map run on a device, a
  simulator or an emulator (`mise run test:device`, which ends with Trail's journey, §7, and runs on
  the one device `MOUNTAYA_DEVICE` names where it is set), since `maplibre_gl`'s map and the platforms'
  location and speech load nowhere else, and prove behaviour no fixture holds. What of the Android
  sides needs no platform to answer runs on the host's JVM as well, as unit tests beside each
  plugin's Kotlin under `android/src/test/` (`mise run test:plugins:android`, which the gate runs):
  the request hook's interceptors and the geolocation's standing in the elements plugin, and the
  location's standing, its provider turned off, what each rate asks of the platform, and what the
  speech answers for an engine that did not start and an audio focus refused in the navigation
  plugin. The iOS sides hold no unit tests; the device tests read them on a simulator, the request
  hook's redirect strip among them: a visitor's cookie cleared while a tile is on its way never
  follows the tile's redirect to another host, and maps let go while their tiles are on their way
  leave the hook's session usable.
- **The coverage test lists every capability with no runner and no scope sentence**, and that list is
  the work left. It ran as `mise run ci:coverage` beside the gate while the list was being worked
  down; the list is empty, so `mise run ci` runs it too, and a capability the registry adds with no
  runner stops the gate the day it lands. It also fails on every name the `dart` column of
  `published` lists for a capability this SDK does not scope that the API baselines under
  `tool/api/` do not declare exactly as the registry spells it (§5), so a name the registry adds or
  a rename it asks for stops the gate the same day, and on a `dart` column whose `scoped`
  disagrees with §11; a scoped capability's names are not read.
- **A fixture is never edited to make a test pass.** A disagreement is a defect here or a defect in
  the contract, and the second is fixed in `schemas` under a new tag.

The sibling checkout is tolerated as absent by a plain `dart test` and refused by `mise run ci`, so a
contributor builds without it and a green gate always means the fixtures ran. CI reads `schemas` at
the commit `siblings.lock` pins.

## 10. Release

- **One version across the repository**: one tag, every package together, and a release refuses to
  publish where an internal pin names a version not being published beside it. The first release is
  0.1.0, as the native SDKs' are.
- **Internal pins are exact; third-party dependencies are caret ranges.** The Flutter SDK constraint
  and `maplibre_gl` are ranges, because a consumer's Flutter and MapLibre are theirs and a pin here
  would fight their toolchain. Below 1.0 a caret range holds one minor, which is the hold a
  dependency that may break in a minor needs. The `intl` range takes in the version the supported
  Flutter releases' `flutter_localizations` pins, or an app that localises with it cannot resolve.
  `package:http`'s range starts at the release that added abortable requests (§4), and
  `package:timezone`'s holds the minor whose full data set `formatDateTime` places an instant by
  (§8).
- **The floors are tested.** `mise run test:floor` resolves, analyses and runs the outside-in
  consumers on the oldest SDKs the constraints admit: the pure consumer on the first Flutter whose
  `dart` is the pure packages' Dart floor as a stable release, and the Flutter app on the Flutter
  packages' Flutter floor. A dependency range a floor SDK's own pins exclude fails there, which is
  why the packages' ranges for `meta`, `clock`, `characters` and `intl` start at what the floor SDKs
  pin, so a floor is a claim the gate checks rather than a number someone typed (§2).
- **`schemaVersion` is generated**, and a test compares it with the sibling checkout's `VERSION`. It
  moves independently of the packages' own version, which moves for reasons of its own.
- **`packageVersion` is printed from `mountaya_client`'s pubspec**, the version every request names
  the SDK by in `X-Mountaya-Client` (§4), so `generate:check` fails where it differs from the
  pubspec. The version moves in a commit of its own before the release, which `mise run version
  <X.Y.Z>` (`scripts/version.sh`) writes and the person commits as "version: Release v<X.Y.Z>":
  the five pubspecs and every exact pin between them, the version the plugins' podspecs and
  Android builds state, `packageVersion` printed again from them by `tool/generate.dart`, once pub
  has fetched the packages `pubspec.lock` pins, from its cache or else from pub.dev, and
  `CHANGELOG.md`'s `[Unreleased]` notes under the version and its date. It edits files alone, and
  run again it changes nothing. The release refuses a file that states another version, as
  `scripts/version.sh --check` lists them, and rewrites none, so the tag it makes names the version
  it publishes.
- **A break in the API baseline needs a major.** Below 1.0 the contract's own rule applies: a minor
  carries what a major carries later, a contract minor may rename an operation, and nothing is
  deprecated before it is removed. From 1.0 a contract operation is retired through a deprecation
  the printer writes (§3), never renamed in place.
- **README snippets compile** against the real packages, in the outside-in consumers (§7), because a
  snippet is the first code a consumer copies: `mise run test:pure` analyses the pure consumer's,
  and `mise run lint:analyze` the Flutter app's, which no build reaches from its `main.dart`. A
  snippet that cannot compile alone is marked `<!-- dart:skip <reason> -->`, as `swift:skip` and
  `kotlin:skip` mark theirs, and `MOUNTAYA_README=write` rewrites the extracted snippets after a
  deliberate change. The same gate, `mise run lint:readme`, holds the README's floors table to the
  files that state each floor (§2).
- **The Dart skill's snippets compile too**, since an agent copies them as a consumer copies the
  README's. `tool/skill_snippets.dart`, run as `mise run lint:skills` among the gates, reads
  `skills/mountaya-sdk-dart/**/*.md` from the `ai` checkout beside this one, a sibling CI checks
  out at the commit `siblings.lock` pins, by the README's fence reader and its skip markers, prints
  the snippets into a pure and a Flutter consumer under `build/skill_snippets/`, each resolved as
  its committed twin under `consumer/` and never committed, and runs `dart analyze --fatal-infos`
  over each, an error told at the fence it stands in. The snippets are read from the skill at gate
  time and never copied here, so the skill and this SDK cannot drift apart unseen. A missing `ai`
  checkout is a note on a laptop and a failure under CI (`CI` set), and the checkout is the one
  place the gate passes over: an `ai` checkout that holds no Dart skill fails it, as does a skill
  with no `SKILL.md` or no snippet the consumers compile, on a laptop and under CI alike, as
  `sdk-swift`'s and `sdk-kotlin`'s skill gates fail theirs. The floors the skill states are held to
  the pubspecs and the plugins' build files, as the README's floors table is (§2): each sentence
  stating `Dart <x> or newer`, `Flutter <x> or newer`, `iOS <x> or newer` or `API level <n> or
  newer` names a floor a package states, and each floor a package states, the pure packages' Dart
  and the plugins' Dart, Flutter, iOS and Android, is stated somewhere in the skill.
- **The changelog is one file.** `CHANGELOG.md` at the root follows Keep a Changelog, its preamble
  saying that the packages' version and the contract's are two numbers and the five packages one
  release, as the native SDKs' say. A version's notes sit under Keep a Changelog's kinds and one
  more, `### Performance`, what a release makes faster or smaller with every answer the same, as the
  native SDKs' changelogs hold it, and the unreleased notes open on the contract tag and the
  registry version they were written against. A change a consumer can see adds a line under `[Unreleased]`,
  which a gate holds. pub.dev shows each package's own `CHANGELOG.md`, so the release writes the
  root's into each package before it publishes, and no package keeps one of its own between
  releases.
- **The licence is the Mountaya SDK License 1.0**, the text the TypeScript packages ship, in English
  and French, never edited for house style. The root carries `LICENSE.txt` and `LICENCE.fr.txt`, as
  the native SDKs do. Each package's directory, which is all pub.dev publishes, carries the English
  text as `LICENSE`, since pub warns on any other name and a dry run that warns fails, and the French
  as `LICENCE.fr.txt`. A gate holds every copy to the bytes of `sdk-typescript`'s where that
  checkout is beside this one, and the release refuses where it is not. The licence is not one the
  Open Source Initiative approves, so pub.dev's score withholds its licence points; that is the
  licence's cost, and nothing here works around it. The examples under `examples/` are published
  under the MIT licence instead, `examples/LICENSE` a copy of `sdk-typescript`'s, so a developer
  copies Trail into an app freely; the same gate holds that copy to its bytes.
- **The glyphs' notice travels with the glyphs.** `THIRD-PARTY-NOTICES.txt` is printed from the
  contract's `sdk/elements/NOTICE` (§3) into the root and into `mountaya_geo` and
  `mountaya_elements_flutter`, the packages whose files carry the glyphs' markup, since a package's
  directory is published alone.
- **Each package publishes its own analysis options.** Every package carries an
  `analysis_options.yaml`: `package:lints`' recommended set for the pure packages and
  `flutter_lints` for the Flutter ones, with strict inference and the rules the conventions name,
  `implementation_imports` raised to an error among them. The page width is `dart format`'s own,
  80, because it is the Dart ecosystem's and a consumer reading this code reads it at that width; the
  native SDKs' wider pages are their ecosystems' choices.
- **pub.dev is the destination.** A package lands under the person who first uploads it and is then
  moved to Mountaya's verified publisher. Each `pubspec.yaml` names the repository's public,
  read-only mirror on GitHub, `https://github.com/mountaya/sdk-dart`, as its `repository`, where
  pub.dev sends a reader; the repository itself is on Entire, where a contributor clones it, and
  `.depot/workflows/mirror.yml`, which `ai` renders, pushes every push of `main` and every `v*` tag
  from there to the mirror, which nothing pushes to by hand. A mirror takes no issues, so each
  names Mountaya's contact page, `https://www.mountaya.com/en/contact/`, as its `issue_tracker`,
  the public page behind the support address the TypeScript and Kotlin packages give, since pub.dev
  takes only an http(s) address there. CI cannot publish, since pub.dev's automated publishing
  trusts a GitHub workflow and this repository runs on Entire and Depot, so a person publishes.
- **Each package reads well on pub.dev.** Its `description` is 60 to 180 characters, the window
  pub.dev's score asks for, and it names up to five `topics` pub.dev lists it under. It carries
  `example/main.dart`, which pub.dev shows as its example: its README's first snippet written as a
  program, a Flutter app's `main` for a plugin, so a change to the one is a change to the other.
  The example is a hand-written file like any other: `mise run lint:analyze` resolves it against the
  package's public libraries, and the format check and the language gate read it, so it writes to
  `stdout` where the README prints.
- **The release tags the commit CI passed, then publishes from the tag.** A release is three steps:
  `mise run version <X.Y.Z>` writes the version into the files; the person commits them as
  "version: Release v<X.Y.Z>" and pushes `main`, which runs CI; and, once CI finished green on that
  commit, `mise run release <X.Y.Z>` runs `scripts/release.sh`, which `--help` describes and
  `--check` proves without running, tagging, pushing or publishing anything; `--credentials` checks
  the pub.dev login alone, which the workspace's release asks before it waits on CI. It makes no
  commit and pushes no `main`, and it does not run the gate again: CI finished green on the exact
  commit stands for it, and `mise run ci:local` runs what CI never does. It refuses, before
  anything happens, every refusal told together with what to do: on a tree that is dirty, off
  `main` or at another commit than Entire's `main`; on a commit CI did not finish green on, which
  Depot is asked; on a version not past every `v*` tag here, on Entire and on the mirror, or
  already tagged elsewhere; on a file that states another version or a `CHANGELOG.md` with no dated section of it; on a
  sibling that is not clean at the commit `siblings.lock` pins, which `sh .agents/siblings
  at-pins` names; on a licence that differs from `sdk-typescript`'s; on pub.dev holding a package
  at a newer version, or at this one where no tag here names this commit; on no pub.dev login,
  read offline from the credentials file `dart pub login` writes, which the release never prints
  and offers to make where a terminal is attached; and, while `ci:local` has not passed on the
  commit, on a host that is not macOS. Then comes the one confirmation, after which it runs
  `mise run disk:check` on its own, since it passes under CI without looking, then starts what the
  device tests run on where none runs, an iOS simulator (any booted one will do, else the one
  `mise.toml` names) and the Android emulator `mise run android:emulator` creates, stopping where
  one cannot start, then `mise run ci:local` under `CI=true` (Xcode's version, the iOS build,
  Trail's iOS size and the device tests), recorded under `.git/mountaya/release/` so a release run
  again does not run it twice on one commit; then `dart pub publish --dry-run` in each package
  with the root's changelog lent to it, so a package pub refuses stops the release before the tag;
  then the annotated tag `v<version>`, its message the version's `CHANGELOG.md` section kept
  verbatim, pushed alone to Entire; then `mountaya_client`, `mountaya_geo`, `mountaya_admin`,
  `mountaya_navigation_flutter` and `mountaya_elements_flutter` published in that order, the pure
  packages before the Flutter ones and each after every package it pins, waiting until each
  version is listed before the next, since an exact pin is installable only then; then the wait,
  ten minutes at most, until the mirror lists the tag and `mirror.yml` makes its GitHub Release.
  pub.dev creates no more than four new packages for one account in a few minutes, so the release
  pauses after every fourth package new to it, and a refusal for that reason stops it with the
  word to run it again a few minutes later. Every changelog copy is removed on any exit, a
  failure's included. Every step reads where it stands from Entire, the mirror and pub.dev, the
  last asked at the one address it never caches, so a release that stopped anywhere is run again
  as it stands: it keeps the tag made here or on Entire, skips the packages pub.dev lists at the
  version, publishes the rest in order, and waits for the mirror.
- **The gate is `mise run ci`**, which one rendered Depot job runs on every push, and
  `mise run ci:quick` is what pre-commit runs: the format check and the lints. `mise run ci` holds
  two tasks among its others. One resolves, analyses and runs the pure consumer, `consumer/pure`,
  which depends on the three pure packages by path, with the `dart` the Flutter SDK carries and no
  Flutter SDK on its path, in the resolution of its own (§2), on the VM; it is what keeps "a Dart
  backend needs no Flutter" honest at the speed a contributor feels it. The other runs the workspace
  on the Flutter SDK, every package's suite, the pure packages' on the VM, and
  the `map` runners included, builds the two plugins' Android sides and the outside-in Flutter app,
  and runs `dart pub publish --dry-run` in each package, so a package pub would refuse fails the gate
  rather than the release. Beside them it runs `mise run test:plugins:android`, the plugins'
  Android sides' unit tests on the host's JVM (§9): each plugin's `testDebugUnitTest`, from the
  outside-in app's Android project, where Flutter's plugin loader includes both plugins, once
  `flutter build apk --config-only` has written the Gradle wrapper that project leaves untracked.
  What those tests hold needs no device, so a defect in it fails every push, CI's included, rather
  than waiting for the device tests. `mise run ci` ends with the size gate, which builds Trail in
  release and holds what the SDK adds to it to its baselines (§7). On macOS the gate also
  builds the plugins' iOS sides, through Swift Package Manager and through CocoaPods, since an app
  may have turned either off, and Trail's iOS release for the size gate; Depot's runner is Linux,
  so CI holds the Android half. The device tests (§9) are a task of their own outside `ci`, run
  where a contributor has a simulator or an emulator. What CI never runs is `mise run ci:local`:
  the Xcode check, the iOS build, Trail's iOS size and the device tests, which the release runs on
  macOS on the commit it tags, so CI and `ci:local` together hold the whole. `ci` also runs `mise
  run test:release`, which holds `scripts/version.sh` and `scripts/release.sh` to their cases in a
  scratch clone, with stand-ins for Entire, the mirror, Depot, mise, pub and pub.dev.
- **One toolchain, pinned once.** `mise.toml` is the one place a tool's version is written. It pins
  the Flutter SDK and not a separate Dart SDK: the pure resolution runs the `dart` that Flutter
  carries, so both tasks compile the pure packages with one compiler by construction, where a second
  pin would drift from the first at the next release of either. It pins Java and the Android SDK as
  `sdk-kotlin` pins them, so the two repositories share one Android installation, and
  `mise run android:packages` installs the platform, build tools and NDK the builds name. A build
  never installs an SDK package: each Android project's `gradle.properties` sets
  `android.builder.sdkDownload=false`, so a missing package fails the build rather than Flutter's
  Gradle plugin installing it, its licence accepted with it; `mise run android:packages` installs
  them, and it is the person's.
  `mise run android:emulator` makes the emulator the device tests run on; and
  `mise run toolchain:check` checks the Xcode version and the Java Flutter actually uses. Each pin is
  the newest stable release that works, and a comment names what holds one back.
- **The gate cleans up before it builds, inside this repository alone**, as `sdk-swift`'s and
  `sdk-kotlin`'s do, since a build that runs the disk out of space fails part-way and stops every
  other program on the machine that writes. `mise run ci` starts with `mise run clean`, then
  `mise run disk:check`, and the device tests' task with `disk:check`. `clean`
  (`scripts/clean.sh`) deletes what this repository's builds left behind and no longer use, and
  never a path outside it: the state the Android sides keep per Gradle version once no wrapper here
  names that version, and the `.dart_tool/` and `build/` of a package or consumer no longer in the
  workspace. `--all` deletes every build directory here instead and `--dry-run` only lists. The
  toolchains the builds run on are machine-wide, shared with every Mountaya checkout beside this
  one, and no gate deletes them: `mise run clean:toolchains` (`scripts/clean-toolchains.sh`) lists
  a Flutter SDK or the Android SDK's command-line tools mise installed at a version no
  `../*/mise.toml` pins, and a platform, build tools, an NDK, a system image or a `mountaya-*`
  emulator device of the shared Android SDK that none names, keeping the newest NDK and build
  tools, the version this checkout runs on and anything a running process holds open, and deletes
  them only with `-- --yes`. It is the person's to run, and an agent is denied it. `disk:check`
  (`scripts/check-disk.sh`) stops the gate before it starts where the disk has less room than a
  first build or a later one needs, figures measured when the scaffold lands and written in the
  script, `MOUNTAYA_MIN_FREE_GB` asking for another, and names `clean -- --all` and, for the person
  to run, `clean:toolchains` as what frees room; it passes under CI, whose runner is sized for the
  gate. Nobody copies the repository to build it elsewhere: a copy builds its own output. The disk
  check, measured where the repository's root is, the clean's refusal to leave the repository and
  the prune of the toolchains are `scripts/lib/upkeep.sh`'s, rendered by `ai` and shared with
  `sdk-swift` and `sdk-kotlin`.

## 11. Deliberate divergences

Departures from `sdk/SPEC.md`, and nothing else. `PARITY.md` reads a ➖ in this SDK's column as a
sentence here, and the conformance suite holds each scope to the bold opening of its sentence (§9).

What every SDK does alike is the contract's and is no departure, so it is not listed here: the
`Exception` suffix on the error classes (`sdk/SPEC.md` §3), a `now` the caller states to
`constructWebhookEvent` (§3), what an app build is and what it may not hold (§1), the requests
MapLibre makes for itself leaving through its own loader, never the transport's waits, hooks,
rate-limit state or `Retry-After` schedule (§1), MapLibre Native's zoom window of 0 to 25.5 (§15),
and a hot-path budget test's title (§10). Each is described where this document resolves it.

- **No studio layer.** The studio is TypeScript-only (§1), so every `studio.*` capability is
  `scoped`.
- **No browser refusal for the secret key.** This SDK publishes no browser target, so it has no
  browser build and `transport.browser.secret-key` is `scoped`. What the contract asks of an SDK
  that builds for an app platform stands in its place (`sdk/SPEC.md` §1, an app build): the core's
  conditional export leaves the secret-key credential, and the admin unit's leaves
  `constructWebhookEvent`, out of every Flutter build, wherever `dart:ui` is available, so an app
  on a phone has no symbol for either, while the Dart VM, a server's and a command-line tool's
  build, keeps them (§4). The prefix check and the server-only guidance remain.
- **`select` narrows the document and not the result type.** Dart has no mapped types. The
  generated result type is returned whole, its fields nullable, and a field the caller did not
  request is `null`.
- **`mountaya_geo` links `mountaya_client`.** Dart has no type-only dependency, so the "never calls
  the network" promise is held by §7 rather than by the graph.
- **A name is collated by a fold, not by the locale's collator.** The contract has the reader's
  locale collate the services' names (`geo.profile.amenity-filter`), and Dart's libraries carry no
  collator: the rule sorts by the fold §8 states, letters before accents before case, which passes
  every case and orders the elements' own words as ICU does, where a name outside them may sort as
  no locale's collator would.
- **Maps on one origin share one credential, and an answer no map claims reaches none where
  several are live.** MapLibre's request hook is the process's one, as MapLibre's slot for it is:
  every live map holds it with its own rules, each map's credential rule anchored to its own
  client's Tile API origin, and a request is given the headers of the map shown last among those
  whose rules find its address, so two maps on one origin with different credentials both send the
  credential of the map shown last, where the TypeScript SDK lets each map override its own. A map
  showing a shared resource under a different credential beside another map on the same origin
  puts `share_token` in its tile URLs, which the Tile API accepts, as a query credential the
  contract otherwise sends as a header. An answer is told to every live map whose sources' tile
  templates or whose style's directory hold its address, and one no map claims, a glyph of
  another host's fonts or a tile of a source a style names by TileJSON elsewhere, is told to the
  one live map where one alone is live and to no map where several are. Each Flutter engine of a
  process routes the answers among its own maps, so an app showing maps in two engines tells such
  an answer to the one live map of each.
- **The map takes no session token a function answers.** `sdk/SPEC.md` §1 holds such a token to
  the credential checks at each request a map makes, and the request hook is handed its headers as
  values set between requests, since a platform channel cannot answer MapLibre's loader at each
  one: the client's headers are read again as each style is asked for, as the Tile API refuses a
  credential and as the client's own requests read a function's token, which a token read for each
  tile would need at every tile, so `MapEngine` refuses a client whose session token is a function,
  and takes a value or the session engine (§8). A share link visitor's cookies, read the same way,
  are taken. While a token the client holds is refused by those checks, the map's requests carry
  the key alone, and while a visitor's `Cookie` is refused, the share token alone, as the contract
  has such an SDK say; a read that throws sends nothing, blocking each request instead (§8).
- **On iOS, a map sends no credential where the app's own network delegate answers a session.**
  The natives install their own session, `sdk-swift`'s hook answering one with no delegate before
  it; here the delegate an app set on `MLNNetworkConfiguration` before the first map is kept, and
  where it answers `sessionForNetworkConfiguration:` MapLibre's requests leave on that session,
  whose redirects the hook never sees. A credential the hook set there would follow a redirect to
  any host, which `sdk/SPEC.md` §1 forbids, so the hook signs none of those requests: the map's
  tiles and style are fetched with no credential, and their refusals are told as any refusal is. A
  request blocked for a credential the client cannot read leaves there with none as well, and its
  failure is told as that error, carrying the read's failure.
  An app keeps its pinning, its cache and its timeouts by setting MapLibre's `sessionConfiguration`
  instead, which the hook's own session is built with (§8).
- **An app's request rules are declarative.** The natives' `transformRequest` is a function their
  request hook calls for each request; the hook here sits on the platform's side, which cannot call
  Dart for each tile, so `MapEngine` takes `requestRules`, each a pattern and the headers a request
  whose address it finds is given, which the hook applies there. A rule sets headers and nothing
  else, so no rule rewrites an address or reads the request it applies to, and the rules are fixed
  for the engine's life.
- **A tile is told loaded as it is received.** `maplibre_gl` shares no native map view, so
  MapLibre's tile events are out of reach: an answer of 200 to 299, or 304, to a tile under one of
  the tile templates of a source the map placed, on any host, stands for that tile loaded, before
  MapLibre parsed it, and one MapLibre takes from its own cache without asking again is never told
  loaded (§8).
- **A base map whose document does not arrive is given back where its request fails, or thirty
  seconds after it was asked for.** `maplibre_gl` reports no style that failed to load, so a
  failure the request hook hears at the address of the style asked for last stands for one, and
  a style still not loaded thirty seconds after it was asked for is told as a failure at its
  address and given back, which a document that arrives and does not parse is: the contract tells
  that error naming no time. A style refused again under a credential the map no longer sends, once
  it was asked for again, is given back at once and told to nobody, its wait ended rather than run
  out.
- **A live map answers the images its layers name before MapLibre asks.** `maplibre_gl` reports no
  image a style lacks, so the renderer adds the ones a layer or a drawn feature names, and the ones a
  vector feature's properties build, read once a layer building them is drawn and again after tiles
  of its source arrive; an id built any other way stays missing, and one only a tile MapLibre took
  from its own cache without asking names waits for the next read.
- **A point query answered at once on a live map answers at the last gesture told.** The renderer
  reads the features under a tap, or a hover something listens for, before telling the gesture,
  so `featuresAt` made from that gesture's handler answers what was read there, and one made
  anywhere else answers nothing; `queryFeaturesAt` reads the renderer at any point and answers
  later.
- **A locate control's fix is a `Future`.** `GeolocateControlEngine.locate()` completes once the
  fix it asked for settles, failing with what the map failed with, where `sdk-swift`'s and
  `sdk-kotlin`'s `locate(onError:)` hand the failure to a callback: a one-shot is a `Future` in
  Dart, so a caller awaits it or routes its error as it routes any other, and `GeolocateControl`
  hands it to its own `onError`, the widget's handler being the native SDKs' callback.
- **A location source hands its positions to a function.** `LocationSource.start` takes the
  function each position is delivered to, where a sequence of values would be a `Stream` in Dart,
  because the engine throws a position it refuses back into the source, as `setPosition` refuses
  one, which a stream's listener cannot do; `LocationSource.fromStream` adapts an app's `Stream`.

None of these scopes a capability: the `map.*` runners prove `MapEngine`, which makes every report.
