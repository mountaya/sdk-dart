// Printed from the READMEs by tool/readme_snippets.dart. Never edit it: edit the
// document, then run
//   mise run readme
// and the diff is the review.
//
// 23 snippets compiled, 0 skipped.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

/// Every Dart snippet of the READMEs this consumer compiles, each in a function of
/// its own, written as a consumer pastes it.
abstract final class ReadmeSnippets {
  /// README.md, line 100.
  static Future<void> snippet1() async {
    final client = Mountaya(
      credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
      language: 'fr',
    );
    final itinerary = await client.studio.itineraries.getItinerary(
      itinerary_id: 'itn_4e5f',
    );
    print('${itinerary.data.name} ${itinerary.status} ${itinerary.requestId}');
    await client.close();
  }

  /// README.md, line 146.
  static Future<void> snippet2() async {
    // The contract tag this build speaks, and the digest of what it was printed from.
    print('$schemaVersion $modelDigest');

    // A client pointed at another environment, its Map Studio API at a staging origin.
    final staging = Mountaya(
      credential: .publishable(key: 'pk_test_0a1b'),
      baseUrls: BaseUrls(rest: Uri.parse('https://api.staging.example.com')),
    );
    print(staging.baseUrls);
    await staging.close();
  }

  /// README.md, line 232.
  static Future<void> snippet3() async {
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
  }

  /// README.md, line 287.
  static Future<void> snippet4() async {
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
  }

  /// README.md, line 338.
  static Future<void> snippet5() async {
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
  }

  /// README.md, line 386.
  static Future<void> snippet6() async {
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
  }

  /// README.md, line 420.
  static Future<void> snippet7() async {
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
  }

  /// README.md, line 476.
  static Future<void> snippet8() async {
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
  }

  /// README.md, line 507.
  static Future<void> snippet9() async {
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
  }

  /// README.md, line 594.
  static Future<void> snippet10() async {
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
  }

  /// README.md, line 676.
  static Future<void> snippet11() async {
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
  }

  /// README.md, line 723.
  static Future<void> snippet12() async {
    final client = Mountaya(
      credential: .publishable(key: 'pk_live_0a1b'),
      onResponse: (report) => print(
        '${report.operationId} ${report.status} attempt ${report.attempt} '
        '${report.requestId} ${report.rateLimit}',
      ),
    );
    await client.close();
  }

  /// README.md, line 744.
  static Future<void> snippet13() async {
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
  }

  /// README.md, line 789.
  static Future<void> snippet14() async {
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
  }

  /// README.md, line 834.
  static Future<void> snippet15() async {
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
  }

  /// README.md, line 870.
  static Future<void> snippet16() async {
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
  }

  /// README.md, line 891.
  static Future<void> snippet17() async {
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
  }

  /// README.md, line 1840.
  static Future<void> snippet18() async {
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
  }

  /// README.md, line 1947.
  static Future<void> snippet19() async {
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
  }

  /// README.md, line 2188.
  static Future<void> snippet20() async {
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
  }

  /// packages/mountaya_client/README.md, line 26.
  static Future<void> snippet21() async {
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
  }

  /// packages/mountaya_geo/README.md, line 27.
  static Future<void> snippet22() async {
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
  }

  /// packages/mountaya_admin/README.md, line 21.
  static Future<void> snippet23() async {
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
  }
}
