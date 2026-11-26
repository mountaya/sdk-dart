/// What a map credits, which labels it relabels, and how it draws a tile
/// specification, run through the published libraries alone.
///
/// `map.style.attribution` proves mapCredits, through `MapEngine`, and the
/// credits' sheet's reading of each credit, creditText and creditLink; and
/// `map.style.label-scope` relabelledBaseLabels, through `MapEngine`.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/credit_text.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.style.attribution', (c) {
    final bare = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final [mountaya] = bare.credits;
    bare.close();
    expectAgrees(c.fixture.constants?['mountayaCredit'], mountaya);
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    final base = <ScriptedSource>[];
    for (final written in listOf(c.inputMap['sources'])) {
      final source = objectOf(written);
      final id = textOf(source['id']);
      // A source the style names by the address of its TileJSON is a base
      // map's, credited as the renderer reads it: by the credit the style
      // states, else by the one its TileJSON answers.
      if (source['tileJson'] case final Object tileJson) {
        base.add(
          ScriptedSource(
            attribution:
                source['attribution'] as String? ??
                objectOf(tileJson)['attribution'] as String?,
            isDrawn: boolOf(source['drawn']),
          ),
        );
        continue;
      }
      map.addSource(
        MapSource.geoJson(
          id: id,
          data: GeoJsonFeatureCollection(const []),
          attribution: source['attribution'] as String?,
        ),
      );
      if (boolOf(source['drawn'])) {
        map.addLayer(
          MapLayer(
            id: '$id-drawn',
            type: tile_schema.TileLayerType.line,
            source: id,
            rank: LayerRank.overlay.rank,
          ),
        );
      }
    }
    surface.baseSources = base;
    final credits = map.credits;
    map.close();
    // The credits are compared as a set, each listed once: the order a
    // renderer lists them in is its own.
    expect(credits.toSet(), hasLength(credits.length), reason: '$credits');
    expectAgrees(
      [...credits]..sort(),
      [for (final credit in listOf(c.expect)) textOf(credit)]..sort(),
    );
    // The sheet reads each credit as the text its markup shows and opens its
    // first link only where that is a web address, so no credit opens a
    // script (SPEC.md section 8, Credits).
    for (final credit in credits) {
      expect(
        creditText(credit),
        isNot(matches(RegExp('<[a-zA-Z/][^>]*>'))),
        reason: credit,
      );
      final link = creditLink(credit);
      expect(link == null || isWebAddress(link), isTrue, reason: credit);
    }
  });

  conformance('map.style.label-scope', (c) {
    final input = c.inputMap;
    List<ScriptedLabel>? labels(String key) => input[key] == null
        ? null
        : [
            for (final written in listOf(input[key]))
              ScriptedLabel(
                id: textOf(objectOf(written)['id']),
                textField: textOf(objectOf(written)['textField']),
              ),
          ];
    final map = MapEngine(
      mapClient(),
      labelLanguage: rest_schema.Language.en,
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map)..baseLabels = labels('base') ?? [];
    for (final label in labels('placed') ?? const <ScriptedLabel>[]) {
      map.addLayer(
        MapLayer(
          id: label.id,
          type: tile_schema.TileLayerType.symbol,
          source: 'placed',
          sourceLayer: 'itinerary_points',
          rank: LayerRank.itineraryPoint.rank,
          layout: {'text-field': label.textField},
        ),
      );
    }
    map.setLabelLanguage(rest_schema.Language(textOf(input['language'])));
    final relabelled = surface.relabelled;
    Object? afterSwitch;
    if (labels('switchTo') case final switchTo?) {
      surface
        ..baseLabels = switchTo
        ..loadStyle();
      afterSwitch = surface.relabelled.skip(relabelled.length).toList();
    }
    map.close();
    expectAgrees({
      'afterSwitch': afterSwitch,
      'relabelled': relabelled,
    }, c.expect);
  });

  conformance('map.specification.style', (c) {
    final input = c.inputMap;
    final specification = tile_schema.TileSpecification.fromJson(
      input['specification'],
    );
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    for (final id in textsOf(input['hidden'])) {
      map.setLayerVisibility(id, visible: false);
    }
    try {
      map.setSpecification(specification, 'specification');
    } on MapException catch (refused) {
      if (map.state.layers.isNotEmpty || map.state.sources.isNotEmpty) {
        fail('a refused specification drew ${map.state.layers}');
      }
      map.close();
      expectAgrees({
        'layers': const <Object?>[],
        'refused': refused.kind.id,
        'sources': const <String, Object?>{},
      }, c.expect);
      return;
    }
    final listed = {
      for (final source in specification.sources)
        for (final layer in source.layers) layer.id,
    };
    // The restricted-stretch layers the map draws beside an itinerary line
    // of its own are no layer of the specification, and are left out.
    final layers = [
      for (final layer in surface.styleLayers)
        if (listed.contains(layer['id'])) {...layer}..remove('rank'),
    ];
    final sources = surface.styleSources;
    map.close();
    expectAgrees({
      'layers': layers,
      'refused': null,
      'sources': sources,
    }, c.expect);
  });
}
