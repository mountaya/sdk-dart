/// The one layer registry, the concepts and the visibility it keeps, and the
/// layers catalogue, run through the published libraries alone.
library;

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.layers.rank-insertion', (c) {
    final input = c.inputMap;
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      final id = textOf(step['id']);
      switch (textOf(step['step'])) {
        case 'place':
          map.addLayer(
            MapLayer(
              id: id,
              type: tile_schema.TileLayerType.line,
              source: 'placed',
              rank: numberOf(step['rank']).toInt(),
            ),
          );
        case 'remove':
          map.removeLayer(id);
        case final other:
          fail('no step is called `$other`');
      }
    }
    final drawn = [
      ...textsOf(input['base']),
      for (final layer in map.state.layers) layer.id,
    ];
    map.close();
    expectAgrees(drawn, c.expect);
  });

  conformance('map.layers.keys', (c) {
    final input = c.inputMap;
    final band = numberOf(input['band']).toInt();
    final key = textOf(input['key']);
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    for (final written in listOf(input['drawn'])) {
      final entry = objectOf(written);
      final content = textOf(entry['content']);
      map.setSpecification(
        tile_schema.TileSpecification.fromJson(
          specificationJson(content, listOf(entry['layers'])),
        ),
        content,
      );
    }
    for (final id in textsOf(input['hidden'])) {
      map.setLayerVisibility(id, visible: false);
    }
    final answer = {
      'keys': map.drawnLayerKeys(),
      'keysInBand': map.drawnLayerKeys(rank: band),
      'layerIds': map.layerIds(key),
      'shown': map.isKeyVisible(key),
    };
    map.close();
    expectAgrees(answer, c.expect);
  });

  conformance('map.layers.visibility', (c) {
    final input = c.inputMap;
    final watched = textsOf(input['watched']);
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    var switches = 0;
    final answers = <Object?>[];
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      switch (textOf(step['step'])) {
        case 'draw':
          final content = textOf(step['content']);
          final layers = [
            for (final id in textsOf(step['layers']))
              {'id': id, 'source_layer': 'poi_food', 'type': 'symbol'},
          ];
          map.setSpecification(
            tile_schema.TileSpecification.fromJson(
              specificationJson(content, layers),
            ),
            content,
          );
        case 'clear':
          map.removeSpecification(textOf(step['content']));
        case 'hide':
          map.setLayerVisibility(textOf(step['layer']), visible: false);
        case 'show':
          map.setLayerVisibility(textOf(step['layer']), visible: true);
        case 'switch':
          switches += 1;
          map.setStyle(Uri.parse('https://tiles.test/base-$switches.json'));
          surface.loadStyle();
        case final other:
          fail('no step is called `$other`');
      }
      answers.add({
        for (final id in watched)
          id: {
            'drawn': switch (_layer(map, id)) {
              final layer? => layer.isHidden ? 'none' : 'visible',
              null => null,
            },
            'shown': map.isLayerVisible(id),
          },
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });

  conformance('map.layers.manifest', (c) {
    // The script is played on a virtual clock, each step's reads and answers
    // settled before the next. A load a closed map refuses is answered with
    // the refusal's kind, `closed`, and any other failure as `failed`.
    fakeAsync((async) {
      final held = Held();
      final map = MapEngine(
        mapClient(httpClient: held),
        geolocation: const InertGeolocation(),
      );
      final told = <Object?>[];
      final listening = map.events().listen((event) {
        if (event is MapEventLayersChange) told.add(_readOf(event.layers));
      });
      final loads = <Object?>[];
      for (final written in listOf(c.inputMap['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'load':
            final index = loads.length;
            loads.add(null);
            unawaited(
              map.loadLayers().then<void>(
                (catalogue) {
                  loads[index] = _readOf(catalogue);
                },
                onError: (Object error) {
                  loads[index] = switch (error) {
                    MapException(kind: MapExceptionKind.closed) => 'closed',
                    _ => 'failed',
                  };
                },
              ),
            );
          case 'close':
            map.close();
          case 'answer':
            final read = numberOf(step['read']).toInt();
            held.answer(read, envelope(catalogueJson(mark: 'read-$read')));
          case 'fail':
            held.refuse(numberOf(step['read']).toInt());
          case 'scope':
            map.setLayersOrganization(step['organization'] as String?);
          case final other:
            fail('no step is called `$other`');
        }
        async.flushMicrotasks();
      }
      final reads = [
        for (final read in held.reads) read.request.url.queryParameters,
      ];
      final holding = _readOf(map.layersManifest);
      // A load still waiting as the script ends holds nothing, before the
      // reads still out are let go.
      final outcomes = [...loads];
      held.release();
      async.flushMicrotasks();
      map.close();
      unawaited(listening.cancel());
      async.flushMicrotasks();
      expectAgrees({
        'held': holding,
        'loads': outcomes,
        'reads': reads,
        'told': told,
      }, c.expect);
    });
  });
}

/// The layer [map] draws under [id], or `null`.
MapLayer? _layer(MapEngine map, String id) {
  for (final layer in map.state.layers) {
    if (layer.id == id) return layer;
  }
  return null;
}

/// The read whose catalogue [catalogue] is, by the mark its elevation
/// carries, or `null` for none.
int? _readOf(tile_schema.Layers? catalogue) {
  final mark = catalogue?.elevation.id;
  if (mark == null || !mark.startsWith('read-')) return null;
  return int.tryParse(mark.substring('read-'.length));
}
