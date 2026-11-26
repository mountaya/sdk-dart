/// What a map draws from the Tile API: its overlays, the instant it asks a
/// stamped overlay for, its base map, a switch of it, and the latest request
/// each slot draws.
///
/// `map.basemap.terrain` proves baseMapOf and terrainVariantOfStyle, and
/// `map.overlays.instant` Geo's timestampedSources, through `MapEngine`. Every
/// runner here goes through the published libraries alone.
library;

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show GeoJsonFeatureCollection;
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.overlays.composition', (c) async {
    final input = c.inputMap;
    final overlays = objectOf(input['overlays']);
    final classic = textsOf(overlays['classic']);
    final enrichment = textsOf(overlays['enrichment']);
    final body = envelope(
      catalogueJson(classic: classic, enrichment: enrichment),
    );
    final map = MapEngine(
      mapClient(httpClient: Serving((request) => (200, body))),
      geolocation: const InertGeolocation(),
    );
    final answers = <Object?>[];
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      String? refused;
      try {
        switch (textOf(step['step'])) {
          case 'overlay':
            if (step['slug'] case final String slug) {
              await map.setOverlay(slug);
            } else {
              await map.clearOverlay();
            }
          case 'add':
            await map.addEnrichment(textOf(step['slug']));
          case 'remove':
            await map.removeEnrichment(textOf(step['slug']));
          case final other:
            fail('no step is called `$other`');
        }
      } on MapException catch (error) {
        refused = error.kind.id;
      }
      final drawn = [
        for (final slug in classic)
          if (map.state.layers.any((layer) => layer.id == '$slug-layer')) slug,
      ];
      if (drawn.length > 1) fail('two classic overlays are drawn: $drawn');
      if (drawn.firstOrNull != map.overlay) {
        fail('the map draws $drawn and names ${map.overlay}');
      }
      answers.add({
        'enrichments': map.enrichments,
        'overlay': drawn.firstOrNull,
        'refused': refused,
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });

  conformance('map.overlays.instant', (c) async {
    final input = c.inputMap;
    final base = textOf(input['tilesBaseUrl']);
    final overlays = [
      for (final written in listOf(input['overlays'])) objectOf(written),
    ];
    final classic = [
      for (final overlay in overlays)
        if (textOf(overlay['kind']) == 'classic') textOf(overlay['slug']),
    ];
    final body = envelope(_stampedCatalogueJson(overlays));
    Uri style(int switches) => Uri.parse('$base/styles/base-$switches.json');
    final map = MapEngine(
      mapClient(
        httpClient: Serving((request) => (200, body)),
        baseUrls: BaseUrls(tiles: Uri.parse(base)),
      ),
      style: style(0),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map)..loadStyle();
    // The addresses the map hands its renderer for the source the overlay
    // [slug] draws from, read off what the map draws, never off the rule.
    List<String> drawnTiles(String slug) => [
      for (final source in map.state.sources)
        if (source.id == _sourceOf(slug)) ...source.tiles,
    ];
    var switches = 0;
    final answers = <Object?>[];
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      Object? toldNow;
      switch (textOf(step['step'])) {
        case 'overlay':
          if (step['slug'] case final String slug) {
            await map.setOverlay(slug);
          } else {
            await map.clearOverlay();
          }
        case 'add':
          await map.addEnrichment(textOf(step['slug']));
        case 'instant':
          await map.setInstant(switch (step['at']) {
            null => null,
            final String at =>
              parseTimestamp(at) ?? fail('`$at` names no instant'),
            final other => fail('`$other` is no instant'),
          });
        case 'switch':
          // Played as `map.basemap.replay` plays a switch whose style
          // arrives.
          switches += 1;
          map.setStyle(style(switches));
          surface.loadStyle();
        case 'fail':
          final slug = textOf(step['source']);
          final first = drawnTiles(slug).firstOrNull ?? fail('no $slug drawn');
          final address = first
              .replaceAll('{z}', '3')
              .replaceAll('{x}', '4')
              .replaceAll('{y}', '5');
          final events = await told(
            map,
            () => surface.failRequest(
              url: address,
              status: numberOf(step['status']).toInt(),
              source: _sourceOf(slug),
            ),
          );
          Object? refused;
          var error = false;
          for (final event in events) {
            switch (event) {
              case MapEventAccessRefused(:final status, :final url):
                if (refused != null) fail('two refusals were told');
                refused = {'status': status, 'url': url};
              case MapEventFailure():
                error = true;
              default:
                fail('a failure told $event');
            }
          }
          toldNow = {'accessRefused': refused, 'error': error};
        case final other:
          fail('no step is called `$other`');
      }
      final drawn = [
        for (final slug in classic)
          if (map.state.layers.any((layer) => layer.id == '$slug-layer')) slug,
      ];
      if (drawn.length > 1) fail('two classic overlays are drawn: $drawn');
      answers.add({
        'enrichments': map.enrichments,
        'instant': map.instant?.millisecondsSinceEpoch,
        'overlay': drawn.firstOrNull,
        'tiles': {
          for (final slug in [...drawn, ...map.enrichments])
            slug: drawnTiles(slug),
        },
        'told': toldNow,
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });

  conformance('map.basemap.terrain', (c) async {
    final input = c.inputMap;
    final terrains = [
      for (final written in listOf(input['terrains']))
        terrainJson(
          textOf(objectOf(written)['slug']),
          textOf(objectOf(written)['light']),
          textOf(objectOf(written)['dark']),
        ),
    ];
    final body = envelope(catalogueJson(terrains: terrains));
    final map = MapEngine(
      mapClient(httpClient: Serving((request) => (200, body))),
      geolocation: const InertGeolocation(),
    );
    final answers = <Object?>[];
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      String? refused;
      try {
        switch (textOf(step['step'])) {
          case 'terrain':
            await map.setTerrain(step['slug'] as String?);
          case 'variant':
            await map.setTerrainVariant(
              tile_schema.TerrainVariant(textOf(step['variant'])),
            );
          case final other:
            fail('no step is called `$other`');
        }
      } on MapException catch (error) {
        refused = error.kind.id;
      }
      final shown = map.state;
      answers.add({
        'refused': refused,
        'style': shown.style?.toString(),
        'terrain': shown.terrain,
        'variant': shown.terrainVariant.value,
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });

  conformance('map.basemap.replay', (c) {
    final input = c.inputMap;
    final bases = objectOf(input['bases']).keys.toList();
    Uri url(String name) => Uri.parse('https://tiles.test/$name.json');
    final map = MapEngine(
      mapClient(),
      style: url(textOf(input['base'])),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map)..loadStyle();
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      switch (textOf(step['step'])) {
        case 'draw':
          final content = textOf(step['content']);
          map.setSpecification(
            tile_schema.TileSpecification.fromJson(
              specificationJson(content, listOf(step['layers'])),
            ),
            content,
          );
        case 'clear':
          map.removeSpecification(textOf(step['content']));
        case 'hide':
          map.setLayerVisibility(textOf(step['layer']), visible: false);
        case 'addByHand':
          // A layer of the caller's own, drawing from a source of the
          // caller's own, added as a caller adds one by hand.
          final layer = objectOf(step['layer']);
          final source = textOf(step['source']);
          map
            ..addSource(
              MapSource.geoJson(
                id: source,
                data: GeoJsonFeatureCollection(const []),
              ),
            )
            ..addLayer(
              MapLayer(
                id: textOf(layer['id']),
                type: tile_schema.TileLayerType(textOf(layer['type'])),
                source: source,
                rank: numberOf(step['rank']).toInt(),
              ),
            );
        case 'switch':
          for (final base in textsOf(step['to'])) {
            map.setStyle(url(base));
          }
          if (boolOf(step['arrives'])) {
            surface.loadStyle();
          } else {
            surface.failStyle();
          }
        case final other:
          fail('no step is called `$other`');
      }
    }
    final shown = bases.firstWhere(
      (base) => url(base) == map.state.style,
      orElse: () => fail('the map shows no base map the case names'),
    );
    final drawn = map.state.layers;
    map.close();
    expectAgrees({
      'base': shown,
      'drawn': [for (final layer in drawn) layer.id],
      'hidden': [
        for (final layer in drawn)
          if (layer.isHidden) layer.id,
      ],
    }, c.expect);
  });

  conformance('map.slots.latest-request', (c) {
    // Every call runs on a virtual clock over an exchange holding each read
    // until a step answers it, and each step settles before the next. A call
    // is withdrawn through its `AbortSignal`, which is how a Dart caller
    // withdraws one.
    fakeAsync((async) {
      final held = Held();
      final map = MapEngine(
        mapClient(httpClient: held),
        geolocation: const InertGeolocation(),
      );
      final signals = <String, AbortSignal>{};
      final contentOf = <(String, String)>[];
      void call(Future<Object?> Function() work) {
        // What a call came to is read off what the map draws.
        work().ignore();
      }

      for (final written in listOf(c.inputMap['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'request':
            final content = textOf(step['content']);
            final request = textOf(step['request']);
            final signal = step['withdrawable'] == true ? AbortSignal() : null;
            if (signal != null) signals[request] = signal;
            contentOf.add((request, content));
            switch (content) {
              case 'itinerary':
                call(() => map.setItinerary(request, signal: signal));
              case 'collection':
                call(() => map.setCollection(request, signal: signal));
              default:
                fail('no content `$content` is asked for by id');
            }
          case 'toggle':
            final content = textOf(step['content']);
            final on = boolOf(step['on']);
            contentOf.add((content, content));
            switch (content) {
              case 'itineraries':
                call(() => map.setItineraries(shown: on));
              case 'zones':
                call(() => map.setZones(shown: on));
              default:
                fail('no content `$content` is switched');
            }
          case 'clear':
            switch (textOf(step['content'])) {
              case 'itinerary':
                map.clearItinerary();
              case 'collection':
                map.clearCollection();
              case 'itineraries':
                call(() => map.setItineraries(shown: false));
              case 'zones':
                call(() => map.setZones(shown: false));
              case final other:
                fail('no content `$other` is cleared');
            }
          case 'answer':
            final request = textOf(step['request']);
            // A read withdrawn before its answer is no longer held, and the
            // answer reaches nobody.
            for (var index = 0; index < held.reads.length; index += 1) {
              final read = held.reads[index];
              if (_readName(read.request) == request && read.isHeld) {
                held.answer(
                  index,
                  envelope(
                    specificationJson('source-$request', [
                      {
                        'id': 'line-$request',
                        'source_layer': 'itinerary_lines',
                        'type': 'line',
                      },
                    ]),
                  ),
                );
                break;
              }
            }
          case 'withdraw':
            signals[textOf(step['request'])]?.abort();
          case final other:
            fail('no step is called `$other`');
        }
        async.flushMicrotasks();
      }
      final drawn = <String, String>{};
      for (final (request, content) in contentOf) {
        if (!map.state.layers.any((layer) => layer.id == 'line-$request')) {
          continue;
        }
        final already = drawn[content];
        if (already != null && already != request) {
          fail('the $content draws both $already and $request');
        }
        drawn[content] = request;
      }
      final reads = [for (final read in held.reads) _readName(read.request)];
      held.release();
      async.flushMicrotasks();
      map.close();
      expectAgrees({
        'drawn': {
          for (final content in [
            'collection',
            'itineraries',
            'itinerary',
            'zones',
          ])
            content: drawn[content],
        },
        'reads': reads,
      }, c.expect);
    });
  });
}

/// The id of the one source the overlay [slug] draws from, as
/// `overlayJson` names it.
String _sourceOf(String slug) => '$slug-source';

/// The layers catalogue a stamping case writes: each of [overlays] one
/// vector source of one fill layer, its `tiles` as written and its
/// capabilities' `server` and `client` sides as written, the classic ones in
/// one classic category and the enrichments in the category keyed
/// `enrichment`, every other member a placeholder.
Map<String, Object?> _stampedCatalogueJson(
  List<Map<String, Object?>> overlays,
) {
  Map<String, Object?> overlay(Map<String, Object?> written) => overlayJson(
    textOf(written['slug']),
    tiles: textsOf(written['tiles']),
    server: boolOf(written['server']),
    client: boolOf(written['client']),
  );
  List<Object?> of(String kind) => [
    for (final written in overlays)
      if (textOf(written['kind']) == kind) overlay(written),
  ];
  return {
    ...catalogueJson(),
    'overlays': [
      {
        'children': of('classic'),
        'id': 'classic',
        'locales': <String, Object?>{},
        'slug': 'conditions',
      },
      {
        'children': of('enrichment'),
        'id': 'stacked',
        'locales': <String, Object?>{},
        'slug': 'enrichment',
      },
    ],
  };
}

/// A read named by its path: the id a specification is asked for by, or the
/// content a toggle reads, `itineraries` or `zones`.
String _readName(http.BaseRequest request) {
  final parts = request.url.pathSegments
      .where((part) => part.isNotEmpty)
      .toList();
  final version = parts.indexOf('v1');
  if (version < 0) return request.url.path;
  final rest = parts.sublist(version + 1);
  if (rest.length == 3) return rest[1];
  return rest.firstOrNull ?? request.url.path;
}
