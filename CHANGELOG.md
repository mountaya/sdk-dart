# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this SDK follows
[semantic versioning](https://semver.org/spec/v2.0.0.html).

The packages' version and the contract version are two different numbers. This file records the
first; `schemaVersion` in `mountaya_client` records the contract tag a release was printed from,
and a contract change reaches this file only when it changes something a caller can see.

The five packages are one release: `mountaya_client`, `mountaya_geo`, `mountaya_admin`,
`mountaya_navigation_flutter` and `mountaya_elements_flutter` are published to pub.dev together, at
one version, and each names its siblings at exactly that version. pub.dev shows each package's own
`CHANGELOG.md`, so the release writes this file into each package before it publishes, and no
package keeps one of its own between releases. `mise run version <version>` moves the notes under
`[Unreleased]` to the version and its date, and `mise run release <version>` tags the commit that
holds them and publishes the five in that order.

## [Unreleased]

- `mountaya_client`: the search docs say which field the fuzzy pass matches. When the full-text pass
  of a search matches nothing, the fuzzy pass compares the query with the name alone, so a match
  it finds is in the name and its `matchedField` is `MatchedField.name`. The docs of
  `ItinerarySearchResult.score`, `ZoneSearchResult.score` and `CollectionSearchResult.score` now
  say so; no type, call or behaviour changes.

## [0.2.0] - 2026-12-01

Written against contract v0.10.0 of `mountaya/schemas` (registry version 21).

- `mountaya_admin`: the usage report names the SDK behind each figure. `UsageDataPoint` and
  `UsageTilePoint` carry `client_name`, a `UsageClientName` (`sdkTypescript`, `sdkSwift`,
  `sdkKotlin`, `sdkDart` or `unknown`), and `client_version`, the version of that SDK its requests
  named in `X-Mountaya-Client`, `"older"` for every version below the ten highest its series
  recorded in the window, or no value when the requests named no version. Both are required
  constructor parameters, so code that builds these points itself names them. They are reported as
  the requests sent them and never change what counts, and a report carries a figure only on the
  days a combination recorded usage.
- `mountaya_admin`: the billing docs describe the calendar-month billing period. Every organization's
  billing period is the calendar month in UTC, from the 1st to its last day, so a spent monthly
  allowance renews on the 1st. The docs of `OrganizationSubscriptionSummary`,
  `OrganizationBillingProvisionParams`, `BillingUnitKind`, `SubscriptionStatus` and the billing
  invoices and payment-method calls now say so; no type, call or behaviour changes.
- `mountaya_geo`: a date in French is set in French typography, as every Mountaya SDK writes it.
  `formatDateTime` writes the first of a month beside a month written as a word as `1er` (`1er janv.
  2027`, `vendredi 1er janvier 2027`), the zone's first, in every French region. A date in digits
  keeps its number (`01/01/2027`, Belgian French's `1/01/27`). Every space inside a French date is a
  no-break space, the join of a date and a time included, so it never breaks across two lines, and
  the elements' readout card and time slider write their dates the same way. Every other language
  reads as before.
- `mountaya_admin`: `SubscriptionDiscount` carries `covers_through`, the last day of usage, in UTC,
  a repeating discount covers, and `PromotionCodePreview` carries `duration_in_months` and
  `covers_through`, what a code would cover were the subscription opened now. `covers_through` is a
  required constructor parameter of `SubscriptionDiscount`, so code that builds one itself names it.
  A repeating discount's `ends_at` is now the start of the day after `covers_through`.
- `mountaya_admin`: `OrganizationSubscription` carries `ended_at` and `end_reason`, a
  `SubscriptionEndReason` (`requested`, `payment-failed` or `payment-disputed`): when and why the
  subscription ended, both null while it has not. A subscription whose payments still fail after
  every retry now ends `payment-failed`, with a final invoice for the requests made since the last
  one, and ends before its `current_period_end_at`. Both are required, so code that builds an
  `OrganizationSubscription` itself names them.
- `mountaya_admin`: `OrganizationCreateParams` carries `terms_accepted`, which must be `true`: the user the
  session token names accepts the Terms of Service on the new organization's behalf and confirms
  that it acts for business purposes, and Mountaya keeps a dated record of it. It is a required
  constructor parameter, so code that creates an organization passes it, once
  that user has accepted. The docs of `WebhookEventActorType` and of the events listing's filters
  say that a change Mountaya's support makes as a person, at their request, reads as that person's.
- `mountaya_client`: the docs of `AgentMessageDeltaEvent` say that a turn the server retries may stream only
  part of its text, or none: the `message` event carries it whole. `mountaya_admin`: the docs of
  `OrganizationCreateParams.terms_accepted` give the Terms of Service's published address.

## [0.1.0] - 2026-11-26

The first release, written against contract v0.9.0 of `mountaya/schemas` (registry version 20).

- `mountaya_client`, for Flutter on Android and iOS and for the Dart VM: `Mountaya`, the client for
  the Map Studio API, the Tile API and the GraphQL Data API, the core of the contract's two units,
  every operation of the core printed from the contract's model as a method named by its
  `operationId` under `studio`, `agent`, `tiles` and `data`, a `walk…` method beside each paged
  listing, with every transport rule the contract
  states: credentials and the session lifecycle, `Credential.publishable`, `Credential.share` and
  `Credential(...)` from its parts, written with dot shorthands, the shapes `PublishableCredential`,
  `SecretCredential` and `ShareCredential`, and a session token as `.value`, `.function`,
  `.minted` over the `rest_schema.Session` a mint answered, or `.source` over a
  `SessionTokenSource` such as `SessionTokenEngine`; retries and idempotency keys, `RetryPolicy`,
  its `waitBudget` among it, and `RequestOptions`, a call's own policy, `timeout` and signal, beside
  the client's `timeout`, 30 seconds unless it names one; conditional writes; a call, a walk
  and an event stream withdrawn by its `AbortSignal`, which each lets go however it ends; every
  header a request carries held to printable ASCII and refused before any request otherwise, and
  `Accept-Language: *` sent by a client given no language; the error ladder under
  `MountayaException`, each class the contract's with `Error` replaced by `Exception`, the next
  step each error names, and `isMountayaException` and `isApiException` reading the name any
  `NamedException` declares, a failure of a type of your own among them; a mint that fails or
  times out minted again, and one your application cancels not, whether it throws an
  `AbortedException`, the reason of your own you aborted an `AbortSignal` with, or
  `package:http`'s `RequestAbortedException`; an HTTP date in `Retry-After`
  carried in whole seconds rounded up; the rate-limit state every
  error and the `onResponse` hook carry; dates as UTC `DateTime`s, read by the contract's anchor,
  which `parseTimestamp` publishes; pagination, a printed walk beside
  each paged listing and `PageWalk` over any page method; field selection, `true` on an object
  selecting its whole subtree; a printed form's file part sent with the media type the contract's
  `encoding` states for it, the printer refusing an encoding it would send as nothing, and a part
  sent by its declaration with the media type you give it, and as `application/octet-stream`
  where you give none; a file as a
  `BinaryResponse`, read as `application/octet-stream` where its answer names no type; and event
  streams that reopen, wait and resume on the contract's schedule, each an `EventStream` of
  `EventFrame`s carrying the decoded `event` and its `id`, every member of a union this build prints
  read as an ordinary event unless the contract names its part. `readingAsUser` names the user a
  collaboration stream is read as where the session token names none, and no other stream takes
  it. `send`, `events`, `walk` and `query` call an operation this build prints no method for by its
  `OperationDeclaration`, whose facts take the defaults no operation states, its `Idempotency-Key`
  and `If-Match` read as `declaresIdempotencyKey` and `isConditional`, and a stream opened so
  carries an `EventRecord` in each frame and no header of the caller's. Every request names the SDK
  that made it, `X-Mountaya-Client: mountaya-dart/<version>`, the version being the packages'
  own, and a call by its declaration may not set it. `mapRequestHeaders` answers the headers a map's
  own request carries, and the map hears each change of them, a token the session engine mints, and
  a session token a function answers or a share link visitor's cookies read otherwise than the read
  before, through a read the elements package alone holds. A value a printed
  method's body refuses to encode fails the future it answers, never the call. The contract's types
  are three libraries imported under a prefix, `rest_schema.dart`, `data_schema.dart` and
  `tile_schema.dart`, every wire enum an open extension type whose constants are named by the
  member's words in lowerCamelCase, the contract's rule for every SDK (`TileLayerType.line`,
  `ActivitySlug.hikingAndTrail` on either surface, `TileSourceSize.size512`,
  `ManeuverType.continue_`), a listing's inline `sort` named as the contract names it
  (`GetItinerariesSort.updatedAtDescending` for `-updated_at`), every printed value equal to itself
  before any field is read, and
  `schemaVersion` names the tag they were printed from and `modelDigest`, beside it and in every
  printed file's header, the digest of the model and the elements' tables they were printed from,
  as the contract defines it, which the conformance report carries too. A web address, the contract's
  `format: uri` and the Data API's `URL`, is a `Url`, an extension type over its text: an answer's
  is kept as the wire sent it, one with no scheme included, and one a request carries is refused
  with no scheme before any request, as a `BaseUrls` override with no scheme is as it is built. A
  Data API operation's `DataOperation` carries the credentials it takes, the success it answers with
  and its field tree, `selection`, printed from the model, and `Credential.headers` takes the call's method: a read
  is one sent with `GET`, `HEAD` or `OPTIONS` in any letter case, or an operation
  `CredentialDeclaration.isRead` declares one, as the transport declares every Data API query, and a
  share token that asks for the visitor's cookies sends a read on the visitor's session, one whose
  operation requires a session token included, and is refused on a write. On the Dart VM
  alone, `SecretCredential` authenticates a server; a conditional export leaves it out of every
  Flutter build.
- `mountaya_admin`, the client's admin unit, for a server that manages an organization, mints
  session tokens or receives webhooks, on the Dart VM and on Flutter for Android and iOS, depending
  on `mountaya_client` alone: importing it hangs the Map Studio API's `admin` group on the client
  you made, `mountaya.admin.<resource>.<operationId>(…)` through `extension ClientAdmin on
  Mountaya`, `postSession` among them, every call held to that client's credential, retries,
  budgets, error ladder and `onResponse`; the types only it reaches are
  `package:mountaya_admin/admin_schema.dart`, imported under the prefix `admin_schema` beside the
  client's `rest_schema`, the word the native SDKs' `AdminSchema` is. On the Dart VM alone,
  `constructWebhookEvent` verifies a webhook delivery's signature and reads it as a typed
  `WebhookEvent`, `UnknownWebhookEvent` for a type this build cannot read; the unit's own
  conditional export leaves it out of every Flutter build. A delivery it refuses is a
  `WebhookSignatureException`, whose `reason` is a `WebhookSignatureReason`: a `MountayaException`
  of the client's ladder, which the unit's barrel publishes and the client's leaves out.
  `sdk/model.json` states the unit of everything printed, and an app that draws a map, edits an
  itinerary, queries the Data API or navigates takes the core alone and links none of the unit.
- `mountaya_geo`, on the same platforms: what Mountaya decides about that data, the contract's rules
  as functions that call nothing, each named as the contract's registry publishes it: distances,
  `haversineMeters`, and units, formatted values in the language you name through `package:intl`
  for the reader's `UnitPreferences`, each preference the wire's own `UnitLength`, `UnitPace`,
  `UnitSlope` or `UnitTemperature`, the elevation profile, `profileCharacteristics` and
  `committedPace` over the REST segments and waypoints, a segment's groups and its road access,
  `roadAccessKindOf` over REST's values and `roadAccessKindOfDataApi` over the Data API's,
  `roadAccessFeatures` cutting its restricted stretches into GeoJSON features and `roadAccessColor`
  colouring each kind, the camera, the map's layers and icons, the map's paint, `MapPaint`, which
  leaves a rank band keyed `__proto__`, `constructor` or `prototype` out, and a point of interest's
  style,
  `poiStyleOf`, the elements' words, `WordBundle.elements` folded by `resolveBundle`, their tokens,
  `ElementTokens`, and their glyph sets, `GlyphSet.marker` and `GlyphSet.control`, a host's own
  built by `GlyphSet.of` and chained by `GlyphSet.chaining`, read by `parseGlyph` and painted as
  `glyphPaint` answers, search rows, an itinerary read by id through `ItineraryResourceEngine` over
  an `ItineraryResourceCache` your elements share, which holds the engines watching it weakly, with
  its legs and its places, and navigation's rules, `readDirectionsSteps`,
  `readItineraryDirectionsSteps`, `readItineraryRoute`, which joins a saved itinerary's segments
  into one route, every arrival before its end a `waypointManeuver` step named by the waypoint
  standing there, `stepInstruction` and the `NavigationInstructionKey` enum, its 34 keys
  `waypoint` and `waypointPlain` among them,
  `followedRouteOf`, whose `FollowedRoute` carries the lengths it was measured with once as
  `measured`, `navigationProgressAt` and `isOffRoute`, the prompts an engine that speaks says,
  `guidancePlanOf`, its `GuidancePlan` of `GuidanceStep`s and `GuidancePrompt`s, and `duePrompt`,
  at `promptMeters` and `promptSlackMeters`, with the
  `NavigationEngine` interface, `RouteFollowingEngine`, and `ScriptedNavigationEngine` for an app's
  tests, each failure a `NavigationError` of its own, equal to itself alone. Every engine is an `Engine`, its `state`, `subscribe()` and `close()`. Under the controls and
  panels: the elements' scope, `ElementsScope` nested by `scopeOf`, and its words, `countedText` and
  `filledText`; the theme's tokens read under a `ThemeScheme` by `themeTokenValue`; the zoom window's
  ends, `zoomLimitReached` and `zoomControlsDisabled`; the layers, points-of-interest and
  preferences pickers' models, `layersPanelSections`, `poiPanelRows` and `preferenceChoices`; and
  the two engines over a map, `LayersSelectionEngine` and `GeolocateControlEngine`, whose `locate()`
  completes as its fix settles and fails with what the map failed with, over
  `LayersSelectionTarget` and `GeolocateControlTarget`. Under the search: `SearchEngine`, which
  waits for the typing to pause, asks one request per branch through the `SearchFetch` you hand it,
  keeps the latest round, falls back once from the visible area and asks again as the camera rests,
  its `state` the `SearchSnapshot` a list shows; `searchQueryChangeOf`, what a settled query asks
  of it, a `SearchQueryChange`, and `trimWhiteSpace`, the white space it trims, its typing pause a
  `SearchPause`; `searchListState`, what a result list shows under a filter, and
  `isSearchListShown`, whether a search box shows it at all; `pickTarget`, what
  picking a result does to a map; the second lines, `describePlace`, `describePoi` and
  `describeWay`; and `dataLanguageFor`. Under the data elements: a profile's chart
  in its 100-unit square, `profileX`, `profileY`, `profileDomain`, `profilePolyline`,
  `profileAreaPath`, `curveStops`, `stretchAt`, `slopeStretches`, `gradeAt`, `scrubGrid`,
  `clampRange`, `placeOnCurve`, `cullCrowdedLabels` and `placeSpans`, with the window a drag or a
  step leaves on its navigator, `movedWindow` with `ProfileWindowPart`, `adjustedWindow` and
  `navigatorStep`, the sample its cursor steps to, `steppedSample`, what the cursor reads as,
  `profileCursorText`, where the card beside it stands, `readoutCardCentre`, and the box a place
  name takes under its distance axis, `axisLabelBox`; its strip, the card at its
  cursor and its chips, `statStripCells`, `profileReadout`, `sectionChipCells` and `amenityStacks`;
  the two tables, `itinerarySegmentRows`, `itineraryWaypointRows`, `segmentRowCell`,
  `waypointRowCell`, `amenityFilter` and `toggleAmenity`; a place's card, `waypointCard`,
  `waypointPropertyValue` and `waypointPropertyLink`; `lineBetween`, `rowAt` and `rowStandsFor`;
  `formatAltitudeRange` and `formatDistanceTick`; and `surfaceColor` and `wayTypeColor`. A place's
  web addresses in `WaypointDetails` are the text the wire sent, never rewritten, and a field's
  date is read by `parseTimestamp`, a text that names no real instant written as it stands.
  `timeZoneViewport` frames every zone of the contract's table, 408 zones and the 28 names a
  runtime reports in another form. `formatDateTime` writes an instant as it reads in any IANA
  zone or link of the tz database's full data set `package:timezone` carries, offsets through 2037
  included: its date in the locale's own style at each `DateLength`, `short` being `3/14/26` in
  American English, its time of day at each `TimeLength`, `short` being `13:00` in German and
  `오후 1:00` in Korean, on the locale's own clock whatever clock the device is set to, or both,
  joined as the locale joins a date of that length and a time, and the long date where neither
  length is named. Geo loads the zone data on first use where the app loaded none, about 431 KB
  compiled only into an app that calls `formatDateTime`; a name the set holds no zone of answers
  `null`. `prepareFormatDateTime()` decodes that data on another isolate, so the first date or time
  written in a zone other than UTC costs the calling isolate nothing; the elements call it after
  their first frame. A Geo value compares equal to itself without
  reading what it holds, so a map that diffs an unchanged collection compares no feature. A number
  is grouped from its locale's own minimum
  grouping digits, by language and region, so 1531 is `1531` in Polish and Spanish and `1.531` in
  Argentine Spanish. A date is written in the Gregorian
  calendar whatever calendar a locale keeps, and a service's name is sorted by a fold rather than a
  locale's collator, which Dart does not carry.
- `mountaya_navigation_flutter`, for Flutter on Android and iOS: `DeviceNavigationEngine`, Geo's
  machine in Dart with the device beside it, and guidance that says each maneuver once, 50 m before
  the end of the step that leads to it, while the traveller is on the route, through your
  `NavigationVoice`; its seams, `DeviceLocationSource`, which reads at the `LocationRate` it is
  made with, every fix a navigation reads by default and fewer for a traveller on foot with
  `LocationRate.walking`, only at full accuracy, never
  asks for location access and reads with the screen off only where `backgroundUpdates` asks and the
  app declares the platform's background location mode, telling its `onError` each failure as a
  `LocationException` whose `kind`, a `LocationExceptionKind`, is in the words all three SDKs share:
  `noProvider`, `providerDisabled`, `permissionRevoked` and `platformFailed` for the reader's own,
  and `backgroundUndeclared` and `audioUndeclared`, on iOS, where background updates are asked for
  and the app declares no background location or no `audio` mode, a position iOS cannot fix yet
  never told, and every failure dropped where no `onError` is given, with nothing thrown and nothing
  in the zone, a debug build writing each to the console once, `ReplayLocationSource`, which walks
  each route from its start on the device's monotonic clock, `LocationSource.fromStream`, telling
  its `onError` each position refused and each error on your stream, and `InertLocationSource`, and
  `SpeechNavigationVoice`, over `AVSpeechSynthesizer` and `TextToSpeech`, saying nothing for an
  instruction your words answer `null` for and telling its `onError` each failure as a
  `SpeechException` whose `kind` is a `SpeechExceptionKind`: `engineUnavailable` once where
  Android's speech engine does not start, and `audioRefused` for each sentence whose audio the
  platform refused and which was said all the same, dropped with a debug build's note where no
  `onError` is given, and `InertNavigationVoice`; and `asValueListenable()` on a `NavigationEngine`.
  Two maneuvers on one vertex are both said, and a route whose first steps have no length says no
  departure. The plugin declares no location permission and starts no foreground service.
- `mountaya_elements_flutter`, for Flutter on Android and iOS: `MapEngine`, the map's state and its
  engine, which your `State` makes and closes in `dispose`, and `MapView`, a map over MapLibre
  Native through `maplibre_gl` drawing that state, every layer ranked as the contract ranks it,
  every tile fetched with your client's credential and `X-Mountaya-Client`, given for the Tile API's
  origin alone, a redirect to another host never carrying it, by MapLibre's own request hook, which
  the plugin's native side holds while a map shows and builds on your own `OkHttpClient` on Android
  (`MountayaElementsPlugin.okHttpClient`) and beside your network delegate on iOS, beside the
  headers of your `requestRules`, each a `MapRequestRule`, a pattern and the headers it gives, the
  waypoint and point-of-interest pins a style names and the stripes of an itinerary's restricted
  stretches, and your markers as pins carrying a glyph, drawn from the engine's glyph set, yours or
  the bundled one; and `Glyph`, a glyph drawn in Flutter. The engine draws itineraries, collections,
  zones and specifications by id or by name, each call withdrawn through its `AbortSignal`, a
  terrain's base map switched with your content drawn again on it, overlays and enrichments from the
  layers catalogue, layers and concepts shown and hidden, and Data API results and three geometry
  slots over the map. The camera moves by `jump`, `ease` and `fly`, frames a box by `fitBounds` on
  the contract's own fit, steps by `zoomIn`, `zoomOut` and `resetNorth`, and frames the device's
  position by `locate`, which never asks for location access, over `DeviceGeolocation`,
  `InertGeolocation` or `Geolocation.fromFunctions`; a pan lock holds what the screen shows; point
  queries answer the features the map drew as `QueriedFeature`, at once by `featuresAt` and from the
  live renderer at any point by `queryFeaturesAt`; `events()` tells taps, long taps, the features
  under a tap or a hovering pointer, which a live map reads from MapLibre only while something
  listens and once a frame at most, at the move the frame ended on, refusals of access and their
  end, a base map given back after a refused switch ending no refusal as it loads again, failed
  requests, each `MapEventFailure` carrying the failure behind it as its `cause` where one is known,
  and the layers catalogue;
  `credits` lists what the map credits, Mountaya's credit once and each drawn source's, its style's
  or, where the style states none, the one its TileJSON states, which the credit button opens as a
  sheet
  whose web links open in the reader's browser; a refused command throws a `MapException` whose
  `MapExceptionKind` is the native SDKs' kind, `layerNotFound`, `terrainNotFound`, `markerNotFound`,
  `overlayNotFound` or `analysisNotFound` for what is not there, each spelled `not-found` as the
  contract spells it. The labels speak the language you give the engine, else your client's, else
  the device's, which labels the map and rides no request. The engine refuses a client whose
  credential is a secret key, or whose session token is a function, with a `ConfigurationException`
  as you make it, before the map makes any request. `ScriptedMapSurface` draws a map nowhere, for an
  app's tests, and plays what a live map hears, a failed request sent under a credential your
  client no longer sends among it (`failRequest(superseded: true)`), which the engine tells to
  nobody where it is a 401 or a 403, as a live map does, and the base map's sources it credits,
  each a `ScriptedSource` in `baseSources`; `MapView` draws on it under
  `flutter test`. `MapControls` floats the map's controls in a corner,
  `ZoomControl` gated by the zoom window, `CompassControl`, `GeolocateControl`, which never asks for
  location access, `PanelControl`, and `DownloadControl` and `DirectionsControl`, each handler
  required; its toggles open `LayersPanel`, `PoiPanel` and `PreferencesPanel`, one at a time, each
  beside its toggle and held inside the window, at most 420 logical pixels tall and no taller than
  the window, its rows scrolling past that, and risen to end at the window's bottom where it would
  pass it, each a popup a screen reader announces and reads alone, the keyboard's focus moved into
  it, closed by Escape and by the platform's back, one back the popup opened last and your
  `PopScope` told nothing, and handing the focus back to its toggle; `SearchControl` renders your
  `SearchEngine`, or one of its own over your `fetch` or the map's client, its rows worded by your
  `wording`, over the map's visible area, moves the
  camera onto a pick and marks it with `setSearchHighlight`, its rows' figures in your `units`, each
  failed request of its own engine handed to `onError`, as both native SDKs hand it, an engine of
  yours telling its own configuration's, and the box following the query you set;
  `ItineraryProfile`, `ItinerarySegmentTable` and `ItineraryWaypointTable` read an itinerary by id
  through your `ItineraryResourceCache`, or render an `ItineraryResourceEngine` of yours through a
  second constructor, `.engine`, so one handed neither or both does not compile, and pin their
  cursor's marker and light the leg pointed at
  on the map beside them (`showCursorMarker`, `writeLegEmphasis`), or hand what is pointed at to
  your `onHover` in place of the map, the segment table lighting too the row of a leg the map's
  pointer hovers, or its collapsed group's, unless you name the row lit in `highlighted`, each
  taking `enabled`, the waypoint table its services in
  `picked` and `onPickedChanged`, with `ItinerarySparkline` and `WaypointCard`, which opens a
  place's links in the app the device opens them in unless you hand `onLinkTap`; every button, row
  and chip is the platform's touch target, 48 density-independent pixels on Android and 44 points
  on iOS, and pressed from a hardware keyboard too, a 2-pixel ring in the `focus-ring` token drawn
  while the keyboard's focus stands on it and never for a finger's; a profile's chip is pressed
  only where you hand `onSegmentTap`, handing it the leg's id, `group:<id>` for a collapsed group,
  and writes nothing to the map; a camera move a control starts jumps where the
  reader turned animations off, and the profile's scale and chips grow with the text scale; a
  scrub redraws the profile's cursor, its card and what reads them and no other part, the POI
  panel draws again as the zoom crosses its note and never once per zoom frame, and a panel's
  redraw draws again the rows it changed and no other; their
  words come from the scope `MountayaScope` nests and their colours from its tokens, read under
  the colour scheme in force, and never from a Material or Cupertino theme. Every engine reads as a
  `ValueListenable` through `asValueListenable()`. A live map tells a failed request and a refusal
  of access for what MapLibre fetches itself, at the address it asked for whatever redirect the
  request followed, a request that reached no answer included on both platforms, a tile naming
  the source it belongs to, which a tile of that source received ends, a
  refusal of a credential your client no longer holds read again and not told, however late the
  answer to a request that left under it arrives and whichever live map's rules signed it, two maps
  on one client included, a style refused again under such a credential given back and told to
  nobody, a read of your client's credential that throws, a cookie source's or a session source's,
  blocking every request the map makes to the Tile API until a read answers, each told as a
  `MapEventFailure` carrying what the read threw, and gives back the base map shown where the style
  asked for fails to arrive or has not loaded in thirty seconds, however quickly your reader taps
  through base maps.
  Every live map holds MapLibre's request hook with its own rules and hears what its sources and
  style name; two maps on one origin send the credential of the map shown last, the last map to go
  gives MapLibre back what it fetched with before, and no request carries a credential once no map
  shows. On iOS a redirect is stripped of exactly the headers the hook set on the request it
  follows, and of every credential header where it leads to another origin, the hook's session is
  kept for the process rather than ended as the last map goes, a delegate that hands MapLibre's
  calls back to the hook never recurses, and where your own network delegate answers a session of
  its own the map's requests are sent unsigned, since the hook never sees their redirects: set
  MapLibre's `sessionConfiguration` instead. An app sets none of `maplibre_gl`'s HTTP settings,
  which would take the hook off. The scope, `WaypointCard` and `ItineraryProfile` have Geo's
  `prepareFormatDateTime` decode the time zones off the UI isolate once their first frame is drawn.
  `deviceTimeZone()` answers the IANA name of the time zone the device keeps, read afresh over the
  plugin's own channel, `TimeZone.autoupdatingCurrent` on iOS and `TimeZone.getDefault()` on
  Android, for an app to hand `formatDateTime`, which Dart cannot read itself, and `null` where no
  native side answers; `withDeviceTimeZone` states it in a test.
- Names aligned with `sdk-swift` and `sdk-kotlin` before the first release, each concept under one
  word, old → new: an engine's `states`, the session's `changes` and `DeviceLocationSource.standings`
  → `subscribe()`, on `Engine`, `NavigationEngine`, `RouteFollowingEngine`,
  `ScriptedNavigationEngine`, `SearchEngine`, `GeolocateControlEngine`, `ItineraryResourceEngine`,
  `LayersSelectionEngine`, `DeviceNavigationEngine`, `MapEngine`, `SessionTokenSource` and
  `SessionTokenEngine`; `DataOperationDeclaration` → `DataOperation`, and `query(fieldTree:)` →
  `DataOperation.selection`; `UrlTemplate.fill` → `UrlTemplate.filled`; `PublishableKey`,
  `SecretKey` and `ShareToken` → `PublishableCredential`, `SecretCredential` and `ShareCredential`;
  `Credential.parts(...)` → `Credential(...)`; `Geometry`, `Point`, `LineString`, `Polygon`,
  `MultiPoint`, `MultiLineString`, `MultiPolygon` and `GeometryCollection` → `GeoJsonGeometry`,
  `GeoJsonPoint`, `GeoJsonLineString`, `GeoJsonPolygon`, `GeoJsonMultiPoint`,
  `GeoJsonMultiLineString`, `GeoJsonMultiPolygon` and `GeoJsonGeometryCollection`, every printed type
  naming them directly where it named the printed `GeoJSON…` aliases, which are gone; the top-level
  `defaultPageSize` and `maxPageSize` → `PageWalk.defaultPageSize` and `PageWalk.maxPageSize`;
  `TypedWebhookEventData` → `WebhookEventPayloadData`, and its `previousAttributes` →
  `previous_attributes`; `MapRefusal` → `MapExceptionKind`, and `windowRefused` →
  `zoomBoundsRefused`; `MapTapped`, `MapLongPressed`, `FeaturesTapped`, `FeaturesHovered`,
  `RequestFailed`, `LayersChanged`, `AccessRefused` and `AccessRestored` → `MapEventTap`,
  `MapEventLongTap`, `MapEventFeatureTap`, `MapEventFeatureHover`, `MapEventFailure`,
  `MapEventLayersChange`, `MapEventAccessRefused` and `MapEventAccessRestored`; `MapSource.type`,
  `MapSourceType` and `MapSourceType.geojson` → `MapSource.kind`, `MapSourceKind` and
  `MapSourceKind.geoJson`, and `MapSource.tiled(type:)` → `MapSource.tiled(kind:)`;
  `MountayaElements` → `MountayaScope`, with `MountayaScope.of`, `tokensOf` and `schemeOf`;
  `ScriptedMapSurface.longPress` → `ScriptedMapSurface.longTap`; the getter `MapEngine.events` →
  the method `MapEngine.events()`, as `subscribe()` is one and both native SDKs' are;
  `NavigationInstructionKey.continueOn` → `NavigationInstructionKey.continue_`, the reserved word
  written as `ManeuverType.continue_` writes it; and `ItineraryProfile(engine:)`,
  `ItinerarySegmentTable(engine:)` and `ItineraryWaypointTable(engine:)` →
  `ItineraryProfile.engine(engine:)`, `ItinerarySegmentTable.engine(engine:)` and
  `ItineraryWaypointTable.engine(engine:)`, the unnamed constructor requiring `cache:`.
- Shapes aligned with `sdk-swift` and `sdk-kotlin` before the first release: a language the elements
  take is REST's `Language`, in `ElementsScopeStatement`, `ElementsScope`, `resolveBundle` (its
  `handedOver` keyed by it), `countedText`, `labelLanguage`, which answers one, `labelLanguages`,
  `WordOverrides.byLanguage`, `PreferencePress.relabel`, `MapEngine(labelLanguage:)`,
  `setLabelLanguage`, `MapState.labelLanguage` and `relabelTextField`'s language, and the maps
  keyed by a language are keyed by it too, `WordBundle.translations` and `WordBundle.partial`,
  `languageEndonyms`, `watermarkLinks` and the names `localizedName` reads;
  `RouteFailedNavigationError` takes its `stackTrace:` by name, and `ScriptedSource` its
  `attribution:`; `SpeechNavigationVoice(language:)` is required;
  `SearchControl` takes `query` and `onQueryChanged`, `isConfined` and `onIsConfinedChanged`, and
  its own engine starts confined to the map's visible area with an empty query; a typing pause is a
  `SearchPause`, `SearchPause.of(duration)` answering `null` below zero and `SearchPause.standard`
  150 ms, so `SearchEngine(pause:)` no longer throws; `addDirections`, `addPlaces`,
  `addIsochrones`, `addSuggestions` and `setPointsOfInterest` take their input positionally, and an
  answer you already hold is drawn by `addDirectionsResult`, `addPlacesResult`,
  `addIsochronesResult`, `addSuggestionsResult` and `setPointsOfInterestResult`, `addMatrix` taking
  its input positionally too; `MapExceptionKind` is open, so a `switch` over it ends in a default
  arm, its `id` the contract's spelling; `selectBoundary` takes REST's `Boundaries` and
  `buildInfoBands` REST's `ItinerarySegment`, the generic forms gone; `walk` takes `headers:`, sent
  on every page; `Response` and `BinaryResponse` read a header in any letter case with
  `header(name)`; every `SessionToken` reads `token`, the token a request would carry;
  `SessionTokenEngine.mint` stays settable, the next mint calling the function set; and the device
  geolocation's two timings are published beside `Geolocation`, `locateMaxFixAge`, a minute, and
  `locateFixWait`, ten seconds; a fix Core Location marks invalid, by a negative accuracy, reaches
  Dart as it came, where `DeviceGeolocation` reads it as none, asking again for a held one and
  answering `unavailable` at once for one it asked for, and `PlatformLocation` drops it, so neither
  plugin's iOS side filters a fix.
- No longer published, as neither native SDK publishes them: `Mountaya.credential` and
  `Mountaya.mapHeaderChanges`, `clientIdentity` and `clientIdentityHeader`, and `geoEquals` and
  `geoHash`, which the Flutter packages still read; `packageVersion`; `defaultTimeout`,
  `defaultWebhookTolerance` and `defaultDecodeOffIsolateAbove`, their values written into the
  signatures that default to them; `BaseUrls.defaultRest`, `defaultTiles` and `defaultData`, which
  `BaseUrls.standard` reads, and `BaseUrls.of`; `verifyWebhookDelivery`; `SystemRandomSource`; the
  `Position` typedef, written `List<double>`; `PixelPadding.none`, written `PixelPadding.all(0)`;
  `ItineraryPaint.standard` and `SegmentPaint.standard`, which `MapPaint.standard` holds;
  `GuidancePlan.prompt`; and the members only their own package reads, which are `@internal` and
  no longer in the API baselines: `MapEngine`'s renderer hooks, `client`, `geolocation`,
  `deviceGeolocation`, `overlay` and its `requestRules` field, `hexColor` and `tokenColor`,
  `CameraTarget.appliedTo`, `GeometrySlot.color`, `rank` and `sourceId`, `MapLayer.toStyleJson`,
  `withProperties` and `withVisibility`, `MapSource.toStyleJson`, `ProfileColoring.classify` and
  `painted`, `ZoomLimit.isKept` and `isReleased`, `ScriptedMapSurface.moveCamera`, `style`,
  `styleLayers` and `styleSources`, `groundMeters`, `segmentIdProperty`, `waypointIdProperty`,
  `ItineraryResourceCache.read`, `watch` and `unwatch`, `RouteFollowingEngine.scripted`,
  `deliverRoute` and `deliverFailure`, `ScriptedRouteRequest.abandon`, `ProfilePlace.cutoffAt` and
  `WordOverrides.languages`, `sections` and `wordsFor`; and the fields `DeviceLocationSource.onError`,
  `ReplayLocationSource.interval` and `metersPerSecond`, and `SpeechNavigationVoice.language`,
  `fallbackLanguage` and `onError`, whose arguments stay. `HoveredItinerary` and
  `hoveredItinerary` stay published, as both native SDKs publish them.
- Published, as both native SDKs publish it: `positionAtMetersRoute(route, meters)` in
  `mountaya_geo`, the position a distance along a `FollowedRoute`, the one `positionAtMeters` places
  on its line, read off the measurement the route keeps from when it was followed, so a host
  walking a route, a camera following the traveller, pays a search a tick and never a measurement
  of the whole line; `ReplayLocationSource` reads it too. The natives overload `positionAtMeters`
  on a route, and Dart, which cannot overload, names the second input apart.
- Every published value of two fields or more takes them as named parameters, `required` where it
  requires them, so two of one type, a range's `from` and `to` or a band's `min` and `max`, never
  swap silently: `AltitudeRange(min:, max:)`, `ProfileRange(from:, to:)`, `ItineraryPlace(id:,
  lngLat:)`, `CursorMarkerPin(color:, glyph:)`, `MapEventFailure(url:, status:)`,
  `GeolocationFix.located(position:, accuracyMeters:)` and every other Geo and elements value so
  written, `ZoomBounds(minZoom:, maxZoom:)` among them; an exception keeps its first argument
  positional, `MapException(kind, name:)`, `SelectionException(path, reason:)` and
  `WebhookSignatureException(reason, message:)`, as `ApiException(status)` does, and
  `MapLayer.fromTile(layer, source:)` keeps the tile layer it reads. No other first field stays
  positional, however much it names the value: `Credential.publishable(key:)`,
  `Credential.share(token:)`, `PublishableCredential(key:)`, `ShareCredential(token:)`,
  `ErrorEntry(message:)`, `MultipartFile(bytes:)`, `HexColor(hex:)`, `DrawingPaint.token(token:)`,
  `HighlightPart(text:)`, `ProfilePlace(placement:)`, `ReadoutBand(measure:)`,
  `ReadoutInstantRow(moment:)`, `SearchSnapshot(query:)`, `SearchPlacePayload(point:)`,
  `SearchPoiPayload(point:)`, `SearchWayPayload(anchor:)`, `SearchWayHighlight(anchor:)`,
  `SearchItineraryPayload(itineraryId:)`, `SearchZonePayload(zoneId:)`,
  `SearchCollectionPayload(collectionId:)`, `WaypointDetailsPhoto(url:)` and
  `WaypointEdit(waypointId:)`. Geo's glyph rules take the
  contract's types where a string stood: `activityMarkerGlyph` REST's `ActivitySlug`, `amenityGlyph`
  and `waypointAmenities` its `WaypointAmenity`, `trailDifficultyRank` its `TrailDifficultyType`,
  `roadAccessGlyph` a `RoadAccessKind`, `defaultWaypointIcon` and `waypointSpriteId` a
  `WaypointIcon`, and
  `zoneLevelColors`, `zoneLevelFallback`, `ReadoutZone.level` and `ReadoutZoneRow.level` its
  `ZoneLevel`, a level the contract adds later read as itself.
- The layers panel is the map studio's (contract registry 14): `LayersPanel` lists the base maps as
  picture cards, the enrichments as switches, the points of interest left to their own panel, the
  classic overlays as picture cards one category at a time behind a segmented control, which opens
  on the category of the overlay drawn and keeps the reader's pick while the panel lives, and,
  where you offer it, `offersTime`, the time: a slider spanning the forecast window an hour a stop,
  from 71 hours back to 144 ahead, laid out around `package:clock`'s `clock` each time the panel
  draws, its days ticked and four of them labelled, its track filled from now to the thumb, a line
  reading the thumb's moment in the device's time zone and its distance from now, and a release
  pinning that moment, or none on now. It steps an hour under each arrow key, reads as an
  adjustable value, and is held where the clock reads past the instants a `DateTime` holds. A card
  shows the picture your `thumbnail` hands for its choice and slug, and its name alone where it
  hands none; `MapControls` takes the same `thumbnail` and `offersTime`, which its layers toggle's
  panel reads, so an app turns both on in one place. Under it, Geo's `layersPanelSections` takes `picked` and `offersTime`, leaves out
  `poisOverlaySlug`, answers the overlays' `categories` as `LayersPanelCategory` values and the time
  as `LayersPanelChoice.time`, and heads every section with a word alone, `LayersPanelHeading.name`
  and its `name` gone; `LayersSelection.instant` and `LayersSelectionEngine.setInstant` hold the
  instant a reader pins and drive it to the map through `LayersSelectionTarget.setInstant`, which a
  target of your own now implements; `overlayInstant`, `timestampedSources` with
  `TimestampedSource` and `tileTimestampParameter`, `timeSliderWindow` with `TimeSliderWindow`,
  `timeWindowPastHours` and `timeWindowFutureHours`, `timeSliderTicks` with `TimeSliderTick`,
  `timeSliderDayStops` and `timeSliderLabelledDays`, `timeSliderRelease` with `TimeSliderRelease`,
  and `timeSliderReadout` with `TimeSliderReadout` are the time's rules; and the elements' words
  gain the time's, `layers.time` and the twelve beside it, four of them counted. `MapEngine`
  draws a classic overlay the server stamps for the instant `setInstant` pins, `instant` reading
  it back, as it is drawn and again as the pin moves, building its sources again under the layers
  drawing from them, across a base-map switch, and from the manifest's own addresses with none
  pinned, a stamped tile refused told at its stamped address; `MapState.instant` holds the pin
  too, and a readout open on the map states the moment the map shows beside its band, read as its
  card is drawn, so a pin moved while it stands moves the moment and leaves the band as it was read
  as the readout opened, `MapReadout` holding no moment of its own.
- Geo's locale formatter writes a time of day (contract registry 15), and is renamed for it before
  the first release, with no deprecation, old → new: `formatDate` → `formatDateTime`, and its
  `length:` → `dateLength:`, beside `timeLength:` and the new `TimeLength`, `short`, the hour and
  the minute, or `medium`, the second too, on the locale's own clock; a date with a time is joined
  as the locale joins a date of that length, from the locale's own patterns, and neither length
  named still writes the long date. `prepareFormatDate` → `prepareFormatDateTime`. Trail writes
  the arrival as its time of day alone, short, and each cut-off as a medium date with a short time.
- Every map matches the hosted embed (contract registry 18). `postOrganizationLookup` moves from
  the admin unit to the core, `client.studio.organizations`, with `rest_schema.Organization`,
  `OrganizationSettings`, `OrganizationLookupParams`, `EmbeddedStudioTheme` and
  `EmbeddedStudioThemeColors`, which `admin_schema` no longer prints. `MapEngine.loadOrganization`
  reads a map's organization once per publishable key and Map Studio API origin, its key in the
  body and no credential sent, shared by every map of the process whose client holds that key and
  sends to that origin, a read that fails or reaches the transport's budget kept by nobody, a
  client holding no publishable key, a share token among them, reading nothing, its
  `Future<Organization?>` answering `null` and throwing nothing, a closed map's included, and a
  closed map answering what it held, refusing as `closed` where its client holds a key and it held
  nothing; `MapEngine.organization` holds the answer and `MapEngine.organizationRead` where the read
  stands, in the five states all three native SDKs name alike, and `MapState` carries
  `organizationRead`, `organization` and `readout`. `MapView` reads it as it first draws the map, and again for each
  engine it is handed, and draws the Mountaya watermark in the top-left corner of the map's safe
  area, 180 logical pixels wide at -4 on both axes from it, so a map drawn full bleed outside a
  `SafeArea` shows it below the status bar and any cutout, over the canvas and under its popups,
  once the read answers that the organization holds no white label, fails, or waits one attempt's
  time budget with no answer, `OrganizationRead.timedOut`, 35 seconds unless the client names
  another, a later answer of white label taking it away, and at once for a client holding no
  publishable key, a press opening Mountaya's site in the reader's language in the device's
  browser; nothing hides it. Geo's `organizationWatermark` answers the mark,
  `watermarkHeight` its height and `watermarkClearance` how far below the safe area's top its frame
  ends; the rule's browser form, which takes the page a map is drawn in, is published by no
  library, as neither native SDK publishes it. The organization's answer serves the watermark
  alone. Geo's
  `GlyphDrawing` gains the drawing's `opacity` and `shadow`, `DrawingShadow`, and `DrawingPaint`
  a `.linear` gradient, `DrawingGradient` and `DrawingGradientStop`, which the elements printer
  now prints, and the watermark is drawn from them. Each of `MapControls`' flags is a plain `bool`
  with a fixed default, `zoom`, `compass`, `layers` and `preferences` true and `geolocate`, `pois`
  and `offersTime` false, so a stack stating nothing shows the zoom, the compass, the layers
  toggle and the preferences toggle where before it showed none; the preferences start at the
  SDK's default units in the scope's language, and no flag, unit, language, base map or colour is
  read from the organization. A right-click or a long press opens a readout of the point,
  `MapView(readout:)`, true by default, which a camera move of the app's, a control's or the
  reader's closes, the reader's as the gesture starts: Geo's `readoutRows` lays out its point of
  interest, the classic overlay's band, read off the overlay's own layers, and moment, the
  terrain, the coordinates with a copy action beneath them, a note to zoom in and the zone, its
  level written in its level's colour, as `ReadoutRow`s, the overlay read by `readoutOverlayOf`,
  in the SDK's default units, the aspect in whole degrees beside its direction's word, a zone's
  window read from JSON numbers alone, and the engine reads
  the terrain off the elevation tiles at the detail zoom, at the TileJSON the catalogue's
  `elevation.url` names and the tile template it states, in `elevationTilesAt`'s order, through
  the client's tile transport, `aspectCardinal` with `AspectCardinal`, `decodeElevation` with
  `ElevationEncoding`, `elevationTilesAt`, `terrainFromElevationTiles`, `ElevationSource`,
  `ElevationTile` and `TerrainReading`, each image decoded by `dart:ui`'s own codec. The layers,
  points-of-interest and preferences panels are laid out as the embed's, over the map's own rect
  rather than the screen's, `panelLayoutOf` with `PanelLayout`, 340 wide, the map's width on a map
  no wider than 576, under a title row, the layer cards three a row and the preferences as cards two a row, from the tokens table's new
  `layout`, which prints as `ElementLayout`. `formatHumidity` and `formatSnowfall` join the unit
  formatters, and `filledTextByName` fills a template's placeholders by name. Every file the
  elements printer prints names the model digest in its header.
- An error's code is typed (contract registry 19). `ApiErrorCode`, printed from the contract's
  model, is every code the Map Studio API, the Tile API and the Data API declare, open, so a code
  a later API sends is kept as sent; `ApiException.code` and `ErrorEntry.code` take it, and
  `ApiException.hasCode` asks whether any entry carries a code. A switch on a code that read a
  `String` reads the constants, `ApiErrorCode.limitReached` for `'LIMIT_REACHED'`, and a
  comparison with the text still holds, since the type is an extension type over it.
- The map keeps its own interface clear of the watermark (contract registry 19). The safe area is
  the insets the operating system reports for its bars and the display cutout, the view's own
  `viewPadding`, which no `MediaQuery` above the map rewrites and the on-screen keyboard neither
  adds to nor shrinks, so nothing the SDK lays over the map moves as the keyboard comes and goes,
  met with where the map stands in the window, read again after every frame that moves it, by a
  scroll view, a sheet or a transform as by a layout. The mark stands at the visual
  top left of the safe area in every layout direction, and `MapCorner`'s names are the corners the
  reader sees, `topRight` the visual top right in a right-to-left layout too. A `MapControls` stack
  in any corner keeps to the safe area and moves clear of the mark's frame by the smallest move, so
  one in the top-left corner starts below it and a top-right one on a narrow map too; the safe area
  and the frame it keeps to are the map's own, which its view tells the engine, so a stack laid
  over more than the map, a header above it among it, stands in the map's corner and clears the
  mark where the map draws it; a stack given no map, and a `PanelControl` used on its own, keep
  clear of the frame measured from the safe area of the space they are laid in. A panel opens
  beside its toggle inside the safe area and below the frame, never beside it, where it would reach
  over it; the label of a tapped marker keeps to the safe area and moves clear of the frame by the
  same smallest move as the readout, drawn above the mark and never over it; the readout's card
  stands with its top-left corner at the point, flipped left or up to stay inside the safe area,
  then moved clear of the frame; and the credits keep to the safe area too. Where nothing inside
  the map clears the frame, the card, the label or the panel opens at the frame's bottom and the
  map's edge cuts it. The frame is held from the first draw, while the read waits too, and released
  once the read answers white label, which Geo's `isWatermarkKeptClear` answers: the predicate
  every native SDK publishes under that name, and the rule an app's own views follow to keep clear
  of the frame exactly when the SDK's do. Geo publishes the
  frame's extent under the four names every native SDK publishes it under, `watermarkWidth`,
  `watermarkHeight`, `watermarkInset` and `watermarkClearance`, beside the layout tokens
  `ElementLayout.watermarkWidth` and `ElementLayout.watermarkInset`, for an app's own views. The
  readout writes its moment in the device's own time zone, which the view reads as it stands and
  afresh as each readout opens, and writes none before the first read answers; while the card is
  open the moment follows the map's instant and the band stays as it was read.
- A search branch that failed shows the elements' own words, `search.error` beside `search.retry`,
  and no longer the message the API wrote, which stays on the error `onError` is handed (contract
  registry 19).
- Each package carries `example/main.dart`, the first snippet of its README written as a program,
  which pub.dev shows as its example, names the pub.dev topics it is listed under, and names its
  documentation, <https://docs.mountaya.com/en/sdks/dart/>, which pub.dev links.
- Trail, the sample app every native SDK ships, under `examples/` and MIT-licensed, so you copy it
  freely: a Flutter app for Android and iOS, `examples/trail`, with a map and its controls, a
  search box, an itinerary's elevation profile and tables, and navigation along the whole
  itinerary on the device's positions or a replay, which runs on its demo itinerary with no key;
  and its session server, `examples/trail_session`, which `mise run trail:session` runs on the Dart
  VM to mint the app's sessions with your secret key. README.md, Examples you can run, says how to
  run both. Trail builds a navigation engine at each Start, as the native SDKs' Trail does, writes
  its words from one `Words` file, takes its notice of a refused map down as the map tells access
  restored, reading the engine's own `isAccessRequired`, caps its sheet's top at the safe area's
  top plus `watermarkClearance`, so it never rises into the watermark's frame, and reads the
  device's time zone through `deviceTimeZone()`, writing no cut-off and no arrival before that
  read answers rather than writing one in UTC.
- No web or desktop build is published. The three pure packages also run on the Dart VM, for a
  server or a command-line tool, and resolve no Flutter there. On iOS each plugin builds through
  Swift Package Manager, Flutter's default, and through CocoaPods. An app that adds
  `mountaya_elements_flutter` takes the iOS deployment target and Android `minSdk` `maplibre_gl`
  asks for, and `mountaya_navigation_flutter` asks only what its own platform calls need. README.md,
  Install, states each package's Dart, Flutter, iOS and Android floors.

### Performance

Every answer is the same to the last digit.

- A client handed no HTTP client sends through one its isolate shares with every other such client,
  which keeps a connection two minutes after its last request where `dart:io` keeps one 15
  seconds, so a reroute minutes later, or a second client, reuses the connection already open, and
  closing a client lets go of its hold alone, the last one closing it.
- A replay finds each position in the measurement its route keeps from when it was followed rather
  than measuring the route at each tick, about 650 microseconds a tick on a route of 6,000 vertices
  before.
- A position read along a followed route walks its coordinates as flat lists of unboxed numbers and
  allocates nothing per stretch, a fix on a route of 6,000 vertices going from about 240 to about
  75 microseconds.
- A map's frame that moves only the camera or the cursor compares none of its layers, `MapState`
  keeping the very list of every part a change does not replace.
- The map's request hook matches an answer against its maps' patterns outside its lock, on Android
  and on iOS.
- Bodies under 256 KiB stay decoded on the calling isolate, as measured.
