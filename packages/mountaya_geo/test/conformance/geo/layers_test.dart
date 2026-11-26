import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart' show Url, parseTimestamp;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  conformance('geo.layers.order', (c) {
    // `poiSourceLayerNames` lists the layers in order, and `poiSourceLayers`
    // writes the same layers as a set, an array whose order says nothing.
    final constants = _object(c.fixture.constants, 'constants');
    expect(constants.keys.toSet(), {
      'layerRankBands',
      'poiSourceLayerNames',
      'poiSourceLayers',
      'tileSourceLayerRanks',
    }, reason: 'the constants the fixture declares');
    // The bands are held in order, bottom to top, each by its kebab-case name
    // with its rank, and every rank the source-layer table gives is a band's.
    final bands = _object(constants['layerRankBands'], 'layerRankBands');
    expectAgrees(
      [
        for (final band in LayerRank.values) [_kebabCase(band.name), band.rank],
      ],
      [
        for (final MapEntry(:key, :value) in bands.entries) [key, value],
      ],
      reason: 'the constant layerRankBands, bottom to top',
    );
    final ranks = {for (final band in LayerRank.values) band.rank};
    for (final MapEntry(key: layer, value: rank)
        in tileSourceLayerRanks.entries) {
      expect(ranks, contains(rank), reason: '`$layer` ranks at no band');
    }
    expectAgrees(poiSourceLayers, constants['poiSourceLayerNames']);
    expect(poiSourceLayers.toSet(), {
      for (final layer in _list(
        constants['poiSourceLayers'],
        'poiSourceLayers',
      ))
        layer,
    }, reason: 'the constant poiSourceLayers, read as a set');
    expectAgrees(tileSourceLayerRanks, constants['tileSourceLayerRanks']);
    expectAgrees(
      MapPaint.standard.layerRanks,
      constants['tileSourceLayerRanks'],
      reason: 'the shipped paint holds the ranks the rule reads',
    );
    expectAgrees(tileLayerRank(_layer(c.inputMap['layer'])), c.expect);
  });

  conformance('geo.layers.paint-zoom-range', (c) {
    expect(c.fixture.constants, isNull);
    final window = paintZoomRange([
      for (final source in _list(c.inputMap['sources'], 'sources'))
        _source(source),
    ]);
    expectAgrees(
      window == null
          ? null
          : {'maxzoom': window.maxZoom, 'minzoom': window.minZoom},
      c.expect,
    );
  });

  conformance('geo.layers.data-geojson', (c) {
    expectAgrees({
      'placePointColor': placePointColor,
      'poiResultPointColor': poiResultPointColor,
      'suggestionAlternativeColor': suggestionAlternativeColor,
      'suggestionChosenColor': suggestionChosenColor,
    }, c.fixture.constants);
    final input = c.inputMap;
    final result = input['result'];
    final drawn = switch (_text(input['kind'], 'kind')) {
      'isochrones' => isochronesGeoJson(
        data_schema.IsochronesResult.fromJson(result),
      ),
      'directions' => directionsGeoJson(
        data_schema.DirectionsResult.fromJson(result),
      ),
      'suggestions' => switch (input['chosen']) {
        null => suggestionsGeoJson(
          data_schema.SuggestionsResult.fromJson(result),
        ),
        final Object chosen => suggestionsGeoJson(
          data_schema.SuggestionsResult.fromJson(result),
          chosen: _whole(chosen, 'chosen'),
        ),
      },
      'places' => placesGeoJson(data_schema.GeocodeResult.fromJson(result)),
      'pois' => poisGeoJson(data_schema.PoisResult.fromJson(result)),
      'matrix' => matrixGeoJson(
        data_schema.MatrixInput.fromJson(input['input']),
        data_schema.MatrixResult.fromJson(result),
      ),
      final kind => fail('`$kind` is no kind of answer'),
    };
    expectAgrees(drawn.toJson(), c.expect);
  });

  conformance('geo.layers.overlay-lookup', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    // Each overlay is given an id of its own, so the one found is answered as
    // the entry the fixture wrote for it, and an overlay two categories hold
    // is told apart by which it is.
    final written = <String, Object?>{};
    final categories = <tile_schema.CategoryOverlays>[];
    final manifest = _object(input['layers'], 'layers');
    for (final (at, item) in _list(manifest['overlays'], 'overlays').indexed) {
      final category = _object(item, 'a category');
      final children = <tile_schema.Overlay>[];
      for (final (place, child) in _list(
        category['children'],
        'children',
      ).indexed) {
        final id = '$at-$place';
        written[id] = child;
        children.add(
          _overlay(_text(_object(child, 'an overlay')['slug'], 'slug'), id: id),
        );
      }
      categories.add(_category(_text(category['slug'], 'slug'), children));
    }
    final kind = switch (input['kind']) {
      null => null,
      'classic' => OverlayKind.classic,
      'enrichment' => OverlayKind.enrichment,
      final other => fail('`$other` is no kind of overlay'),
    };
    final found = findOverlay(
      _layers(overlays: categories),
      _text(input['slug'], 'slug'),
      kind: kind,
    );
    expectAgrees(found == null ? null : written[found.id], c.expect);
  });

  conformance('geo.layers.isochrone-color', (c) {
    expectAgrees({'ramp': isochroneRamp}, c.fixture.constants);
    expectAgrees(
      isochroneColor(_whole(c.inputMap['index'], 'index')),
      c.expect,
    );
  });

  conformance('geo.layers.matrix-width', (c) {
    expectAgrees({
      'maxWidth': matrixLineMaxWidth,
      'minWidth': matrixLineMinWidth,
    }, c.fixture.constants);
    final input = c.inputMap;
    expectAgrees(
      matrixLineWidth(
        _number(input['value'], 'value'),
        _number(input['min'], 'min'),
        _number(input['max'], 'max'),
      ),
      c.expect,
    );
  });

  conformance('geo.layers.poi-style', (c) {
    expectAgrees({
      'styles': {
        for (final MapEntry(:key, :value) in poiCategoryStyles.entries)
          key.value: _writtenStyle(value),
      },
    }, c.fixture.constants);
    final style = poiStyleOf(
      data_schema.POICategory(_text(c.inputMap['category'], 'category')),
    );
    expectAgrees(style == null ? null : _writtenStyle(style), c.expect);
  });

  conformance('geo.layers.poi-category', (c) {
    expectAgrees({
      'categories': {
        for (final MapEntry(:key, :value) in poiTileCategories.entries)
          key: value.value,
      },
    }, c.fixture.constants);
    expectAgrees(
      poiCategoryOf(_text(c.inputMap['category'], 'category'))?.value,
      c.expect,
    );
  });

  conformance('geo.layers.selection', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    fakeAsync((time) {
      // A map that answers every command at once, and its catalogue read as
      // the `catalogue` step lands it.
      final script = _MapScript(
        catalogue: _slugCatalogue(input['catalogue']),
        answersAtOnce: true,
      );
      final map = script.map('map', shows: _textOrNull(input['shows']));
      final engine = LayersSelectionEngine(map: map);
      final snapshots = <Object?>[];
      try {
        for (final item in _list(input['steps'], 'steps')) {
          final step = _object(item, 'a step');
          switch (_text(step['step'], 'step')) {
            case 'catalogue':
              script.land(script.firstOpenRead());
            case 'shows':
              map.terrain = _textOrNull(step['terrain']);
            case final command:
              _play(engine, command, step);
          }
          time.flushMicrotasks();
          snapshots.add(_writtenSelection(engine.state));
        }
      } finally {
        engine.close();
        time.flushMicrotasks();
      }
      expectAgrees({
        'calls': [
          for (final call in script.calls)
            {'command': call.command, 'slug': call.slug},
        ],
        'snapshots': snapshots,
      }, c.expect);
    });
  });

  conformance('geo.layers.selection-outcome', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    fakeAsync((time) {
      // Every catalogue read and every command is held open until a step
      // settles it, each numbered from 0 in the order sent, across maps.
      final script = _MapScript(
        catalogue: _slugCatalogue(input['catalogue']),
        answersAtOnce: false,
      );
      final maps = <String, _ScriptedMap>{
        for (final MapEntry(:key, :value) in _object(
          input['maps'],
          'maps',
        ).entries)
          key: script.map(
            key,
            shows: _textOrNull(_object(value, 'a map')['shows']),
          ),
      };
      final engine = LayersSelectionEngine();
      final snapshots = <Object?>[];
      try {
        for (final item in _list(input['steps'], 'steps')) {
          final step = _object(item, 'a step');
          switch (_text(step['step'], 'step')) {
            case 'map':
              engine.configure(switch (step['map']) {
                null => null,
                final String name =>
                  maps[name] ?? fail('the case names no map `$name`'),
                final other => fail('`$other` names no map'),
              });
            case 'catalogue':
              script.land(_whole(step['read'], 'read'));
            case 'fail':
              script.land(
                _whole(step['read'], 'read'),
                failure: const _Failed(),
              );
            case 'accept':
              script.settle(_whole(step['call'], 'call'));
            case 'refuse':
              script.settle(
                _whole(step['call'], 'call'),
                refusal: const _Refused(),
              );
            case final command:
              _play(engine, command, step);
          }
          time.flushMicrotasks();
          snapshots.add({
            ..._writtenSelection(engine.state),
            'refused': engine.state.refusal != null,
          });
        }
      } finally {
        engine.close();
        time.flushMicrotasks();
      }
      expectAgrees({
        'calls': [
          for (final call in script.calls)
            {'command': call.command, 'map': call.map, 'slug': call.slug},
        ],
        'snapshots': snapshots,
      }, c.expect);
    });
  });

  conformance('geo.layers.selection-instant', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    fakeAsync((time) {
      // Played as `geo.layers.selection-outcome` plays its script, every
      // catalogue read and every command held open until a step settles it,
      // each numbered from 0 in the order sent, across maps.
      final script = _MapScript(
        catalogue: _slugCatalogue(input['catalogue']),
        answersAtOnce: false,
      );
      final maps = <String, _ScriptedMap>{
        for (final MapEntry(:key, :value) in _object(
          input['maps'],
          'maps',
        ).entries)
          key: script.map(
            key,
            shows: _textOrNull(_object(value, 'a map')['shows']),
          ),
      };
      final engine = LayersSelectionEngine();
      final snapshots = <Object?>[];
      try {
        for (final item in _list(input['steps'], 'steps')) {
          final step = _object(item, 'a step');
          switch (_text(step['step'], 'step')) {
            case 'map':
              engine.configure(switch (step['map']) {
                null => null,
                final String name =>
                  maps[name] ?? fail('the case names no map `$name`'),
                final other => fail('`$other` names no map'),
              });
            case 'catalogue':
              script.land(_whole(step['read'], 'read'));
            case 'fail':
              script.land(
                _whole(step['read'], 'read'),
                failure: const _Failed(),
              );
            case 'accept':
              script.settle(_whole(step['call'], 'call'));
            case 'refuse':
              script.settle(
                _whole(step['call'], 'call'),
                refusal: const _Refused(),
              );
            case 'instant':
              // A pin that names no instant is no `DateTime`, which is how a
              // typed SDK refuses it: none is pinned.
              engine.setInstant(_pin(step['at']));
            case final command:
              _play(engine, command, step);
          }
          time.flushMicrotasks();
          snapshots.add({
            'instant': engine.state.instant?.millisecondsSinceEpoch,
            'overlay': engine.state.overlay,
            'refused': engine.state.refusal != null,
          });
        }
      } finally {
        engine.close();
        time.flushMicrotasks();
      }
      expectAgrees({
        'calls': [
          for (final call in script.calls)
            if (call.command == 'instant')
              {
                'command': call.command,
                'instant': call.instant?.millisecondsSinceEpoch,
                'map': call.map,
              }
            else
              {'command': call.command, 'map': call.map, 'slug': call.slug},
        ],
        'snapshots': snapshots,
      }, c.expect);
    });
  });

  conformance('geo.layers.overlay-instant', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final pinned = _pin(input['pinned']);
    final reading = _number(input['nowMs'], 'nowMs');
    // A `DateTime` holds no NaN, so no Dart clock reads no instant, which is
    // how a typed SDK refuses such a reading: the case is answered as the
    // rule answers with no reading, the pin itself, or no moment.
    if (reading.isNaN) {
      expectAgrees(pinned?.millisecondsSinceEpoch, c.expect);
      return;
    }
    final moment = overlayInstant(pinned, _reading(reading));
    expectAgrees(moment.millisecondsSinceEpoch, c.expect);
  });

  conformance('geo.layers.tile-timestamp', (c) {
    expectAgrees({'parameter': tileTimestampParameter}, c.fixture.constants);
    final input = c.inputMap;
    // An instant that names no moment is no `DateTime`, which is how a typed
    // SDK refuses it: nothing is asked.
    final instant = _pin(input['instant']);
    if (instant == null) {
      expectAgrees(const <Object?>[], c.expect);
      return;
    }
    final asked = timestampedSources(
      _stampingCatalogue(input['catalogue']),
      _textOrNull(input['overlay']),
      instant,
    );
    expectAgrees([
      for (final source in asked)
        {'source': source.sourceId, 'tiles': source.tiles},
    ], c.expect);
  });

  conformance('geo.layers.time-window', (c) {
    expectAgrees({
      'futureHours': timeWindowFutureHours,
      'pastHours': timeWindowPastHours,
    }, c.fixture.constants);
    final input = c.inputMap;
    final window = _window(input['nowMs']);
    expectAgrees({
      'instantsAt': [
        for (final stop in _list(input['stops'], 'stops'))
          window.dateAt(_whole(stop, 'a stop'))?.millisecondsSinceEpoch,
      ],
      'maxValue': window.maxValue,
      'nowValue': window.nowValue,
      'startMs': window.start?.millisecondsSinceEpoch,
      'valuesOf': [
        for (final instant in _list(input['instants'], 'instants'))
          window.valueAt(_pin(instant)),
      ],
    }, c.expect);
  });

  conformance('geo.layers.time-slider', (c) {
    expectAgrees({
      'dayStops': timeSliderDayStops,
      'labelledDays': [
        for (final MapEntry(:key, :value) in timeSliderLabelledDays.entries)
          {'days': key, 'word': value},
      ],
    }, c.fixture.constants);
    final input = c.inputMap;
    final window = _window(input['nowMs']);
    final released = timeSliderRelease(
      window,
      _whole(input['release'], 'release'),
    );
    expectAgrees({
      // The fill runs from the stop of the clock's reading, and the slider is
      // held where the track holds no instant, as the layers panel draws it.
      'fillFrom': window.nowValue,
      'held': window.start == null ? 'layers.timeUnavailable' : null,
      'released': switch (released) {
        null => null,
        final release => {'pin': release.pin?.millisecondsSinceEpoch},
      },
      'ticks': [
        for (final tick in timeSliderTicks(window))
          {'value': tick.value, 'word': tick.word},
      ],
      'value': window.valueAt(_pin(input['pinned'])),
    }, c.expect);
  });

  conformance('geo.layers.time-readout', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final window = _window(input['nowMs']);
    expectAgrees([
      for (final value in _list(input['values'], 'values'))
        if (timeSliderReadout(window, _whole(value, 'a stop'))
            case final readout)
          {
            'instant': readout.instant?.millisecondsSinceEpoch,
            'offset': {'count': readout.count, 'word': readout.word},
          },
    ], c.expect);
  });

  conformance('geo.layers.picker-rows', (c) {
    expectAgrees({
      'enrichmentCategory': enrichmentCategorySlug,
      'poisOverlay': poisOverlaySlug,
    }, c.fixture.constants);
    final input = c.inputMap;
    final selected = _object(input['selection'], 'selection');
    final locked = _texts(input['locked'], 'locked');
    final sections = layersPanelSections(
      LayersSelection(
        // A catalogue still to be read is none.
        catalogue: switch (input['catalogue']) {
          null => null,
          final Object written => _namedCatalogue(written),
        },
        terrain: _textOrNull(selected['terrain']),
        overlay: _textOrNull(selected['overlay']),
        enrichments: _texts(selected['enrichments'], 'enrichments'),
      ),
      _text(input['language'], 'language'),
      isLocked: locked.contains,
      picked: _textOrNull(input['picked']),
      offersTime: switch (input['time']) {
        null => false,
        final bool offered => offered,
        final other => fail('`time` is no boolean: $other'),
      },
    );
    Object? pressed;
    if (_textOrNull(input['press']) case final slug?) {
      final (section, row) =
          [
            for (final section in sections)
              for (final row in section.rows)
                if (row.slug == slug) (section, row),
          ].firstOrNull ??
          fail('no row of `$slug` stands');
      final asked = layersPanelPress(section.choice, row);
      pressed = switch (asked.choice) {
        null => {'locked': asked.slug},
        final choice => {'command': choice.id, 'slug': asked.slug},
      };
    }
    expectAgrees({
      'pressed': pressed,
      'sections': [
        for (final section in sections)
          {
            // The overlays alone name the categories their switch offers.
            if (section.choice == LayersPanelChoice.overlay)
              'categories': [
                for (final category in section.categories)
                  {'name': category.name, 'slug': category.slug},
              ]
            else if (section.categories.isNotEmpty)
              'categories': fail('the ${section.choice.id} names categories'),
            'category': section.category,
            'choice': section.choice.id,
            'heading': {'word': section.heading.word},
            'rows': [
              for (final row in section.rows)
                {
                  'checked': row.isChecked,
                  'label': row.label,
                  'mark': row.mark?.id,
                  'slug': row.slug,
                },
            ],
          },
      ],
    }, c.expect);
  });

  conformance('geo.layers.poi-rows', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final hidden = _texts(input['hidden'], 'hidden');
    final offer = poiPanelRows(
      _texts(input['drawn'], 'drawn'),
      (key) => !hidden.contains(key),
      keys: input['keys'] == null ? null : _texts(input['keys'], 'keys'),
      // A group is labelled by its id, which the fixture names it by.
      groups: switch (input['groups']) {
        null => null,
        final Object groups => [
          for (final item in _list(groups, 'groups'))
            if (_object(item, 'a group') case final group)
              PoiPanelGroup(
                id: _text(group['id'], 'id'),
                label: _text(group['id'], 'id'),
                keys: _texts(group['keys'], 'keys'),
              ),
        ],
      },
    );
    final zoom = _number(input['zoom'], 'zoom');
    final minZoom = switch (input['minZoom']) {
      null => null,
      final Object floor => _number(floor, 'minZoom'),
    };
    expectAgrees({
      'master': offer.isAnyVisible,
      'note': !(zoom >= poiPanelNoteZoom(minZoom)),
      'rows': [
        for (final row in offer.rows)
          {'id': row.id, 'keys': row.keys, 'on': row.isVisible},
      ],
    }, c.expect);
  });
}

/// What a refused command completes with.
final class _Refused implements Exception {
  const _Refused();

  @override
  String toString() => 'Refused';
}

/// What a failed catalogue read completes with.
final class _Failed implements Exception {
  const _Failed();

  @override
  String toString() => 'Failed';
}

/// One command a map was given, and the future it answers with.
final class _Call {
  _Call(this.map, this.command, this.slug, {this.instant});

  final String map;
  final String command;
  final String? slug;

  /// The instant an `instant` command pins, or `null` for none.
  final DateTime? instant;
  final Completer<void> answer = Completer<void>();
}

/// The maps a case names, every catalogue read and every command they are
/// given numbered from 0 in the order sent, across maps.
final class _MapScript {
  _MapScript({required this.catalogue, required this.answersAtOnce});

  /// The catalogue every read lands.
  final Layers catalogue;

  /// Whether a command is answered as it is given, or held until a step
  /// settles it.
  final bool answersAtOnce;

  final List<Completer<Layers>> reads = [];
  final List<_Call> calls = [];

  /// The map [name] names, reporting it shows [shows].
  _ScriptedMap map(String name, {String? shows}) =>
      _ScriptedMap(name, this)..terrain = shows;

  Future<Layers> read() {
    final read = Completer<Layers>();
    reads.add(read);
    return read.future;
  }

  Future<void> give(
    String map,
    String command,
    String? slug, {
    DateTime? instant,
  }) {
    final call = _Call(map, command, slug, instant: instant);
    calls.add(call);
    if (answersAtOnce) call.answer.complete();
    return call.answer.future;
  }

  /// The first read no step landed.
  int firstOpenRead() {
    final open = reads.indexWhere((read) => !read.isCompleted);
    return open < 0 ? fail('no catalogue read is open') : open;
  }

  /// Lands the read [read] with [catalogue], or fails it with [failure] where
  /// one is given.
  void land(int read, {Object? failure}) {
    if (read < 0 || read >= reads.length || reads[read].isCompleted) {
      fail('the catalogue read $read was never sent, or landed');
    }
    if (failure == null) {
      reads[read].complete(catalogue);
    } else {
      reads[read].completeError(failure);
    }
  }

  /// Settles the command [call], refused with [refusal] where one is given.
  void settle(int call, {Object? refusal}) {
    if (call < 0 || call >= calls.length || calls[call].answer.isCompleted) {
      fail('the command $call was never given, or settled');
    }
    final answer = calls[call].answer;
    if (refusal == null) {
      answer.complete();
    } else {
      answer.completeError(refusal);
    }
  }
}

/// One map of a [_MapScript], each read and command it is given held there.
final class _ScriptedMap implements LayersSelectionTarget {
  _ScriptedMap(this.name, this.script);

  final String name;
  final _MapScript script;

  @override
  String? terrain;

  @override
  Future<Layers> loadLayers() => script.read();

  @override
  Future<void> setTerrain([String? slug]) => script.give(name, 'terrain', slug);

  @override
  Future<void> setOverlay(String slug) => script.give(name, 'overlay', slug);

  @override
  Future<void> clearOverlay() => script.give(name, 'overlay', null);

  @override
  Future<void> addEnrichment(String slug) =>
      script.give(name, 'add-enrichment', slug);

  @override
  Future<void> removeEnrichment(String slug) =>
      script.give(name, 'remove-enrichment', slug);

  @override
  Future<void> setInstant(DateTime? instant) =>
      script.give(name, 'instant', null, instant: instant);
}

/// Plays the selection's command [command] the [step] states.
void _play(
  LayersSelectionEngine engine,
  String command,
  Map<String, Object?> step,
) {
  switch (command) {
    case 'terrain':
      engine.setTerrain(_text(step['slug'], 'slug'));
    case 'overlay':
      engine.setOverlay(_textOrNull(step['slug']));
    case 'enrichment':
      engine.toggleEnrichment(_text(step['slug'], 'slug'));
    default:
      fail('`$command` is no step');
  }
}

Map<String, Object?> _writtenSelection(LayersSelection selection) => {
  'enrichments': selection.enrichments,
  'overlay': selection.overlay,
  'terrain': selection.terrain,
};

Map<String, Object?> _writtenStyle(PoiStyle style) => {
  'color': style.color.opacity == 1
      ? style.color.hex
      : fail('a pin colour is opaque'),
  'glyph': style.glyph,
};

/// The catalogue a selection fixture writes by slug: its `terrains`, and its
/// `overlays` as a `classic` category and the `enrichment` one.
Layers _slugCatalogue(Object? json) {
  final catalogue = _object(json, 'catalogue');
  final overlays = _object(catalogue['overlays'], 'overlays');
  return _layers(
    overlays: [
      _category('classic', [
        for (final slug in _texts(overlays['classic'], 'classic'))
          _overlay(slug),
      ]),
      _category(enrichmentCategorySlug, [
        for (final slug in _texts(overlays['enrichment'], 'enrichment'))
          _overlay(slug),
      ]),
    ],
    terrains: [
      for (final slug in _texts(catalogue['terrains'], 'terrains'))
        _terrain(slug),
    ],
  );
}

/// The catalogue a picker fixture writes: its terrains and its categories,
/// each entry by its slug and the names its `locales` hold, every other member
/// a placeholder no picker reads.
Layers _namedCatalogue(Object? json) {
  final catalogue = _object(json, 'catalogue');
  return _layers(
    overlays: [
      for (final item in _list(catalogue['overlays'], 'overlays'))
        if (_object(item, 'a category') case final category)
          _category(_text(category['slug'], 'slug'), [
            for (final child in _list(category['children'], 'children'))
              if (_object(child, 'an overlay') case final overlay)
                _overlay(
                  _text(overlay['slug'], 'slug'),
                  locales: tile_schema.Locales.fromJson(overlay['locales']),
                ),
          ], locales: tile_schema.Locales.fromJson(category['locales'])),
    ],
    terrains: [
      for (final item in _list(catalogue['terrains'], 'terrains'))
        if (_object(item, 'a terrain') case final terrain)
          _terrain(
            _text(terrain['slug'], 'slug'),
            locales: tile_schema.Locales.fromJson(terrain['locales']),
          ),
    ],
  );
}

const tile_schema.Locales _noLocales = tile_schema.Locales(
  de: null,
  en: null,
  es: null,
  fr: null,
  it: null,
  ja: null,
  zh: null,
);

/// The catalogue of [overlays] and [terrains], with a placeholder in every
/// other member, which no layer rule reads.
Layers _layers({
  List<tile_schema.CategoryOverlays> overlays = const [],
  List<tile_schema.Terrain> terrains = const [],
}) => tile_schema.Layers(
  elevation: tile_schema.Elevation(
    id: 'elevation',
    tile_size: tile_schema.ElevationTileSize.size512,
    url: Url('https://tiles.example.invalid/elevation'),
  ),
  itineraries: _overlay('itineraries'),
  overlays: overlays,
  terrains: terrains,
  zones: _overlay('zones'),
);

/// The category [slug] of [children], with a placeholder in every other
/// member.
tile_schema.CategoryOverlays _category(
  String slug,
  List<tile_schema.Overlay> children, {
  tile_schema.Locales locales = _noLocales,
}) => tile_schema.CategoryOverlays(
  children: children,
  id: slug,
  locales: locales,
  slug: slug,
);

/// The overlay [slug] names, its id [id] or its slug, with a placeholder in
/// every other member.
tile_schema.Overlay _overlay(
  String slug, {
  String? id,
  tile_schema.Locales locales = _noLocales,
}) => tile_schema.Overlay(
  capabilities: const tile_schema.OverlayCapabilities(
    client: tile_schema.OverlaySupportedCapabilities(timestamp: false),
    server: tile_schema.OverlaySupportedCapabilities(timestamp: false),
  ),
  content_type: tile_schema.OverlayContentType.png,
  id: id ?? slug,
  locales: locales,
  slug: slug,
  sources: const [],
);

/// The terrain [slug] names, its variants placeholders no rule reads.
tile_schema.Terrain _terrain(
  String slug, {
  tile_schema.Locales locales = _noLocales,
}) {
  final variant = tile_schema.TerrainVariantConfig(
    style: tile_schema.TerrainVariantAsStyle(
      url: Url('https://tiles.example.invalid/$slug/style'),
    ),
    tiles: tile_schema.TerrainVariantAsTiles(
      size: tile_schema.TerrainTileSize.size512,
      url: Url('https://tiles.example.invalid/$slug/tiles'),
    ),
  );
  return tile_schema.Terrain(
    id: slug,
    locales: locales,
    slug: slug,
    variants: tile_schema.TerrainVariants(dark: variant, light: variant),
  );
}

/// The tile layer a fixture writes: its `source_layer`, `type`, `zoom_min`
/// and `zoom_max` as written, and a placeholder in every other member.
tile_schema.TileLayer _layer(Object? json) {
  final layer = _object(json, 'a layer');
  return tile_schema.TileLayer(
    id: 'layer',
    key: '',
    layout: null,
    paint: null,
    source_layer: _textOrNull(layer['source_layer']) ?? 'layer',
    type: tile_schema.TileLayerType(_textOrNull(layer['type']) ?? 'line'),
    zoom_max: layer['zoom_max'] == null
        ? 22
        : _whole(layer['zoom_max'], 'zoom_max'),
    zoom_min: layer['zoom_min'] == null
        ? 0
        : _whole(layer['zoom_min'], 'zoom_min'),
  );
}

/// The tile source a fixture writes, its `layers` as written and a
/// placeholder elsewhere.
tile_schema.TileSource _source(Object? json) {
  final source = _object(json, 'a source');
  return tile_schema.TileSource(
    id: 'source',
    layers: [
      for (final layer in _list(source['layers'], 'layers')) _layer(layer),
    ],
    tiles: const [],
    type: tile_schema.TileSourceType.vector,
    zoom_max: 14,
    zoom_min: 0,
  );
}

/// The instant a fixture pins, an RFC 3339 instant read as the wire reads one
/// (`parseTimestamp`), or `null` for none, and for a text that names no
/// instant, which no `DateTime` holds.
DateTime? _pin(Object? json) => switch (json) {
  null => null,
  final String text => parseTimestamp(text),
  _ => fail('$json is neither an instant nor null'),
};

/// The clock reading [milliseconds] from the epoch, a whole number.
DateTime _reading(double milliseconds) => DateTime.fromMillisecondsSinceEpoch(
  milliseconds == milliseconds.truncateToDouble()
      ? milliseconds.toInt()
      : fail('the reading $milliseconds is no whole millisecond'),
  isUtc: true,
);

/// The last instant a `DateTime` holds, 8.64e15 milliseconds from the epoch.
const int _lastInstant = 8640000000000000;

/// The window a case's clock reading, `nowMs`, lays out.
///
/// A `DateTime` holds no NaN, so no Dart clock reads no instant: a case whose
/// clock reads none is played on the reading of a Dart clock that lays out
/// the same track, a track of no instant, the last instant a `DateTime`
/// holds, whose track would end past it.
TimeSliderWindow _window(Object? nowMs) {
  final reading = _number(nowMs, 'nowMs');
  return timeSliderWindow(
    reading.isNaN
        ? DateTime.fromMillisecondsSinceEpoch(_lastInstant, isUtc: true)
        : _reading(reading),
  );
}

/// The catalogue a stamping fixture writes: its categories, each overlay by
/// its `slug`, the `server` and `client` sides of its `capabilities`, and its
/// `sources`, each its `id` and its `tiles`, every other member a placeholder
/// no rule of the time reads.
Layers _stampingCatalogue(Object? json) {
  final catalogue = _object(json, 'catalogue');
  return _layers(
    overlays: [
      for (final item in _list(catalogue['overlays'], 'overlays'))
        if (_object(item, 'a category') case final category)
          _category(_text(category['slug'], 'slug'), [
            for (final child in _list(category['children'], 'children'))
              if (_object(child, 'an overlay') case final overlay)
                _stampedOverlay(overlay),
          ]),
    ],
  );
}

/// The overlay a stamping fixture writes, its capabilities and its sources
/// as written.
tile_schema.Overlay _stampedOverlay(Map<String, Object?> overlay) {
  final capabilities = _object(overlay['capabilities'], 'capabilities');
  bool side(String name) =>
      switch (_object(capabilities[name], name)['timestamp']) {
        final bool timestamp => timestamp,
        final other => fail('`$name.timestamp` is no boolean: $other'),
      };
  final slug = _text(overlay['slug'], 'slug');
  return tile_schema.Overlay(
    capabilities: tile_schema.OverlayCapabilities(
      client: tile_schema.OverlaySupportedCapabilities(
        timestamp: side('client'),
      ),
      server: tile_schema.OverlaySupportedCapabilities(
        timestamp: side('server'),
      ),
    ),
    content_type: tile_schema.OverlayContentType.png,
    id: slug,
    locales: _noLocales,
    slug: slug,
    sources: [
      for (final item in _list(overlay['sources'], 'sources'))
        if (_object(item, 'a source') case final source)
          tile_schema.TileSource(
            id: _text(source['id'], 'id'),
            layers: const [],
            tiles: _texts(source['tiles'], 'tiles'),
            type: tile_schema.TileSourceType.vector,
            zoom_max: 14,
            zoom_min: 0,
          ),
    ],
  );
}

Map<String, Object?> _object(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object'),
};

List<Object?> _list(Object? json, String what) => switch (json) {
  final List<Object?> list => list,
  _ => fail('`$what` is not a list'),
};

String _text(Object? json, String what) => switch (json) {
  final String text => text,
  _ => fail('`$what` is no text: $json'),
};

String? _textOrNull(Object? json) => switch (json) {
  null => null,
  final String text => text,
  _ => fail('$json is neither text nor null'),
};

List<String> _texts(Object? json, String what) => [
  for (final item in _list(json, what)) _text(item, what),
];

double _number(Object? json, String what) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('`$what` is no number: $json'),
};

int _whole(Object? json, String what) => switch (json) {
  final int value => value,
  final double value when value == value.truncateToDouble() => value.toInt(),
  _ => fail('`$what` is no whole number: $json'),
};

/// [name], a member's lowerCamelCase name, in the kebab case the contract
/// writes a band's name in: `streetviewCoverage` as `streetview-coverage`.
String _kebabCase(String name) => name.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '-${match[0]?.toLowerCase()}',
);
