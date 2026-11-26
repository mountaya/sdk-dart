// Printed from the READMEs by tool/readme_snippets.dart. Never edit it: edit the
// document, then run
//   mise run readme
// and the diff is the review.
//
// 25 snippets compiled, 1 skipped.
// Skipped, README.md:1135: a State class, which no function body can declare; consumer/flutter_app/lib/main.dart owns its engine the same way.
library;

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

/// Every Dart snippet of the READMEs this consumer compiles, each in a function of
/// its own, written as a consumer pastes it.
abstract final class ReadmeSnippets {
  /// README.md, line 931.
  static Future<void> snippet1() async {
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
  }

  /// README.md, line 1015.
  static Future<void> snippet2() async {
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
  }

  /// README.md, line 1174.
  static Future<void> snippet3() async {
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
  }

  /// README.md, line 1247.
  static Future<void> snippet4() async {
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
  }

  /// README.md, line 1302.
  static Future<void> snippet5() async {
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
  }

  /// README.md, line 1329.
  static Future<void> snippet6() async {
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
  }

  /// README.md, line 1368.
  static Future<void> snippet7() async {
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
  }

  /// README.md, line 1393.
  static Future<void> snippet8() async {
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
  }

  /// README.md, line 1419.
  static Future<void> snippet9() async {
    final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
    String? picked;
    CameraPose? resting;
    final view = MapView(
      engine: map,
      onTap: (tap) => picked = tap.marker,
      onCameraChanged: (camera) => resting = camera,
    );
  }

  /// README.md, line 1446.
  static Future<void> snippet10() async {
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
  }

  /// README.md, line 1509.
  static Future<void> snippet11() async {
    final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
    final here = await map.queryFeaturesAt([200, 140]);
    final layers = {for (final feature in here) feature.layer};
  }

  /// README.md, line 1524.
  static Future<void> snippet12() async {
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
  }

  /// README.md, line 1556.
  static Future<void> snippet13() async {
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
  }

  /// README.md, line 1626.
  static Future<void> snippet14() async {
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
  }

  /// README.md, line 1663.
  static Future<void> snippet15() async {
    final map = MapEngine(Mountaya(credential: .publishable(key: 'pk_live_0a1b')));
    final organization = await map.loadOrganization();
    final branded = organization?.white_label ?? false;
    final view = MapView(engine: map, readout: false);
  }

  /// README.md, line 1694.
  static Future<void> snippet16() async {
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
  }

  /// README.md, line 1751.
  static Future<void> snippet17() async {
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
  }

  /// README.md, line 1811.
  static Future<void> snippet18() async {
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
  }

  /// README.md, line 1874.
  static Future<void> snippet19() async {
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
  }

  /// README.md, line 1982.
  static Future<void> snippet20() async {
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
  }

  /// README.md, line 2019.
  static Future<void> snippet21() async {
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
  }

  /// README.md, line 2072.
  static Future<void> snippet22() async {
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
  }

  /// README.md, line 2146.
  static Future<void> snippet23() async {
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
  }

  /// packages/mountaya_navigation_flutter/README.md, line 20.
  static Future<void> snippet24() async {
    final mountaya = Mountaya(
      credential: .publishable(key: 'pk_live_0a1b', sessionToken: const .value('sess_2c3d')),
    );
    final location = DeviceLocationSource();
    final voice = SpeechNavigationVoice(
      language: 'fr-FR',
      words: (instruction) => switch (instruction.key) {
        NavigationInstructionKey.goal ||
        NavigationInstructionKey.goalPlain => 'Vous êtes arrivé',
        _ => '',
      },
    );
    final navigation = DeviceNavigationEngine<data_schema.DirectionsInput>(
      route: (input, signal) async {
        final found = await mountaya.data.directions(
          input: input,
          options: RequestOptions(signal: signal),
        );
        if (found.routes?.firstOrNull case data_schema.DirectionsRoute(
          geometry: GeoJsonLineString(:final coordinates),
          :final steps,
        )) {
          final read = readDirectionsSteps(
            steps,
            coordinateCount: coordinates.length,
          );
          return NavigationRoute(line: coordinates, steps: read.steps);
        }
        throw Exception('No route joins these waypoints.');
      },
      location: location,
      voice: voice,
    );
    navigation.start(
      const data_schema.DirectionsInput(
        activity: data_schema.ActivitySlug.hikingAndTrail,
        waypoints: [
          [6.8652, 45.9237],
          [6.9271, 45.9682],
        ],
      ),
    );
    // The app that made each closes it, the engine first.
    navigation.close();
    location.close();
    await voice.close();
  }

  /// packages/mountaya_elements_flutter/README.md, line 21.
  static Future<void> snippet25() async {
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
  }
}
