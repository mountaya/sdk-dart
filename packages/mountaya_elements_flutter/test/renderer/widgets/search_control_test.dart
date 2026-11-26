import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/camera_motion.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/camera_motion_kind.dart';
import 'package:mountaya_elements_flutter/src/map/engines/map_engine.dart';
import 'package:mountaya_elements_flutter/src/map/testing/scripted_map_surface.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/mountaya_scope.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/search_control.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../conformance/map/map_fixtures.dart';

/// A point every place the search answers stands at.
const List<double> _point = [6.87, 45.92];

/// What the Data API answers a request: the places [places] names, and an itinerary named
/// `Tour du Mont Blanc`, each branch alone.
Future<data_schema.SearchResult> _answer(
  data_schema.SearchInput input,
  AbortSignal signal,
) async {
  final targets = input.targets;
  if (targets.places == true) {
    return data_schema.SearchResult.fromJson({
      'places': {
        'places': [
          for (final (index, name) in const ['Chamonix', 'Champex'].indexed)
            {
              'category': 'POPULATED_PLACE',
              'label': '',
              'name': name,
              'osm': {
                'id': '$index',
                'key': 'place',
                'type': 'NODE',
                'value': 'city',
              },
              'point': _point,
            },
        ],
      },
    });
  }
  if (targets.itineraries == true) {
    return data_schema.SearchResult.fromJson({
      'itineraries': {
        'count': 1,
        'itineraries': [
          {
            'id': 'itinerary-0',
            'name': 'Tour du Mont Blanc',
            'distance': 16093.44,
            'ascent': 1000,
          },
        ],
      },
    });
  }
  return data_schema.SearchResult.fromJson(const <String, Object?>{});
}

/// The typing pause that asks a round as the query is typed.
final SearchPause _noPause =
    SearchPause.of(Duration.zero) ?? fail('a pause of zero is a pause');

SearchEngine _search() => SearchEngine(
  configuration: const SearchConfiguration(
    fetch: _answer,
    targets: [
      data_schema.SearchTarget.itineraries,
      data_schema.SearchTarget.places,
    ],
  ),
  pause: _noPause,
);

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

/// The text the box holds.
String _boxText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

/// Whether the scope toggle shows the search confined to the visible area.
bool _shownConfined(WidgetTester tester) =>
    tester
        .widget<Semantics>(
          find.ancestor(
            of: find.text('Search this area only'),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics && widget.properties.toggled != null,
            ),
          ),
        )
        .properties
        .toggled ==
    true;

/// Types [text] into the box and lets the round answer.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.showKeyboard(find.byType(EditableText));
  tester.testTextInput.enterText(text);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump();
}

void main() {
  testWidgets('shows the rows of the query typed, the match set strong', (
    tester,
  ) async {
    final search = _search();
    addTearDown(search.close);
    await tester.pumpWidget(_host(SearchControl(engine: search)));
    expect(find.text('Search for a place or an itinerary'), findsOneWidget);
    await _type(tester, 'cha');
    expect(search.isOpen, isTrue);
    expect(find.text('Chamonix', findRichText: true), findsOneWidget);
    expect(find.text('Champex', findRichText: true), findsOneWidget);
    expect(find.text('Tour du Mont Blanc', findRichText: true), findsOneWidget);
    final title = tester.widget<RichText>(
      find.text('Chamonix', findRichText: true),
    );
    final parts = (title.text as TextSpan).children
        ?.whereType<TextSpan>()
        .first;
    expect(parts?.children?.whereType<TextSpan>().first.text, 'Cha');
    expect(
      parts?.children?.whereType<TextSpan>().first.style?.fontWeight,
      FontWeight.w700,
    );
  });

  testWidgets('a filter shows its sections alone', (tester) async {
    final search = _search();
    addTearDown(search.close);
    await tester.pumpWidget(_host(SearchControl(engine: search)));
    await _type(tester, 'cha');
    await tester.tap(find.text('Itineraries'));
    await tester.pump();
    expect(find.text('Tour du Mont Blanc', findRichText: true), findsOneWidget);
    expect(find.text('Chamonix', findRichText: true), findsNothing);
    await tester.tap(find.text('Places'));
    await tester.pump();
    expect(find.text('Chamonix', findRichText: true), findsOneWidget);
    expect(find.text('Tour du Mont Blanc', findRichText: true), findsNothing);
  });

  testWidgets('a pick flies the map onto the row and marks it', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    final surface = ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    await tester.pumpWidget(_host(SearchControl(engine: search, map: map)));
    await _type(tester, 'cha');
    expect(find.text('Search this area only'), findsOneWidget);
    await tester.tap(find.text('Chamonix', findRichText: true));
    await tester.pump();
    final move = surface.moves.last;
    expect(move.motion.kind, CameraMotionKind.fly);
    expect(move.target.center, _point);
    expect(move.target.zoom, pointZoom);
    expect(
      map.state.sources.map((source) => source.id),
      contains('mountaya-search-highlight'),
    );
    expect(search.isOpen, isFalse);
    expect(find.text('Chamonix', findRichText: true), findsNothing);

    await tester.pumpWidget(_host(const SizedBox()));
    expect(
      map.state.sources.map((source) => source.id),
      isNot(contains('mountaya-search-highlight')),
    );
  });

  testWidgets('a pick is marked in the accent of the scheme in force, which a '
      'later scheme leaves as it was drawn', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    // A host's tokens, its accent another under each scheme.
    final tokens = ElementTokens.standard.copyWith(
      accent: const ThemeToken(
        light: HexColor(hex: '#1c7ed6'),
        dark: HexColor(hex: '#E64980'),
      ),
    );
    Widget view(ThemeScheme scheme) => MountayaScope(
      tokens: tokens,
      scheme: scheme,
      child: _host(SearchControl(engine: search, map: map)),
    );
    Object? mark() => map.state.layers
        .where((layer) => layer.id == 'mountaya-search-highlight-place')
        .firstOrNull
        ?.layout['icon-image'];
    String markIn(ThemeScheme scheme) {
      final accent = themeTokenValue(tokens.accent, scheme);
      return 'poi-icon-point-${accent.hex.substring(1).toLowerCase()}';
    }

    await tester.pumpWidget(view(ThemeScheme.dark));
    await _type(tester, 'cha');
    await tester.tap(find.text('Chamonix', findRichText: true));
    await tester.pump();
    expect(mark(), markIn(ThemeScheme.dark));
    expect(markIn(ThemeScheme.dark), isNot(markIn(ThemeScheme.light)));

    await tester.pumpWidget(view(ThemeScheme.light));
    await tester.pump();
    expect(mark(), markIn(ThemeScheme.dark));
  });

  testWidgets('the scope toggle confines the search', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    await tester.pumpWidget(_host(SearchControl(engine: search, map: map)));
    await _type(tester, 'cha');
    expect(search.isConfined, isFalse);
    expect(search.camera, isNotNull);
    await tester.tap(find.text('Search this area only'));
    await tester.pump();
    expect(search.isConfined, isTrue);
  });

  testWidgets('a query the app holds drives the engine and the box, and an '
      'edit tells it', (tester) async {
    final search = _search();
    addTearDown(search.close);
    final told = <String>[];
    Widget view(String query) => _host(
      SearchControl(engine: search, query: query, onQueryChanged: told.add),
    );
    await tester.pumpWidget(view('cha'));
    expect(search.query, 'cha');
    expect(_boxText(tester), 'cha');
    await tester.pumpWidget(view('tour'));
    expect(search.query, 'tour');
    expect(_boxText(tester), 'tour');
    expect(told, isEmpty, reason: 'a value the app hands is not told back');
    await _type(tester, 'champ');
    expect(told, ['champ']);
    expect(search.query, 'champ');
    await tester.tap(find.bySemanticsLabel('Clear the search'));
    await tester.pump();
    expect(told, ['champ', '']);
    expect(search.query, '');
  });

  testWidgets('a scope the app holds confines the engine, a toggle tells it, '
      'and with no map it confines nothing', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    final told = <bool>[];
    Widget view(bool confined, {MapEngine? on}) => _host(
      SearchControl(
        engine: search,
        map: on,
        isConfined: confined,
        onIsConfinedChanged: told.add,
      ),
    );
    // An engine the app builds starts free of the visible area.
    expect(search.isConfined, isFalse);
    await tester.pumpWidget(view(true, on: map));
    expect(search.isConfined, isTrue);
    await tester.pumpWidget(view(false, on: map));
    expect(search.isConfined, isFalse);
    expect(told, isEmpty, reason: 'a value the app hands is not told back');
    await _type(tester, 'cha');
    expect(_shownConfined(tester), isFalse);
    await tester.tap(find.text('Search this area only'));
    await tester.pump();
    expect(told, [true]);
    expect(search.isConfined, isTrue);
    expect(_shownConfined(tester), isTrue);
    await tester.pumpWidget(view(true));
    expect(search.isConfined, isFalse);
  });

  testWidgets('its own engine starts with no query and confined to the '
      'visible area of the map, unless the app holds another scope', (
    tester,
  ) async {
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(_host(SearchControl(map: map, fetch: _answer)));
    expect(_boxText(tester), '');
    await _type(tester, 'cha');
    expect(_shownConfined(tester), isTrue);
    await tester.pumpWidget(_host(const SizedBox()));
    await tester.pumpWidget(
      _host(SearchControl(map: map, fetch: _answer, isConfined: false)),
    );
    await _type(tester, 'cha');
    expect(_shownConfined(tester), isFalse);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('onSelected stands in for the pick', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    final surface = ScriptedMapSurface(map);
    final picked = <SearchRow>[];
    addTearDown(search.close);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(SearchControl(engine: search, map: map, onSelected: picked.add)),
    );
    await _type(tester, 'cha');
    await tester.tap(find.text('Champex', findRichText: true));
    await tester.pump();
    expect(picked.single.title, 'Champex');
    expect(surface.moves, isEmpty);
  });

  testWidgets('strings name the words the box reads', (tester) async {
    final search = _search();
    addTearDown(search.close);
    await tester.pumpWidget(
      _host(
        SearchControl(
          engine: search,
          strings: const {'search.placeholder': 'Find a summit'},
        ),
      ),
    );
    expect(find.text('Find a summit'), findsOneWidget);
  });

  testWidgets('a row\'s figures are stated in the units the app hands', (
    tester,
  ) async {
    final search = _search();
    addTearDown(search.close);
    await tester.pumpWidget(
      _host(
        SearchControl(
          engine: search,
          units: const UnitPreferences(
            language: 'en',
            length: UnitLength.imperial,
          ),
        ),
      ),
    );
    await _type(tester, 'tour');
    expect(find.textContaining('10 mi'), findsOneWidget);
  });

  testWidgets('each failure of a branch\'s request of its own engine is '
      'handed on once', (tester) async {
    final failure = StateError('no answer');
    final errors = <Object>[];
    await tester.pumpWidget(
      _host(
        SearchControl(
          fetch: (input, signal) async => throw failure,
          targets: const [data_schema.SearchTarget.places],
          onError: errors.add,
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.testTextInput.enterText('cha');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump();
    expect(errors, [failure]);
    expect(find.text('The search could not be completed.'), findsOneWidget);
    // A state the same failure still stands in tells nothing again.
    await tester.tap(find.text('Places'));
    await tester.pump();
    expect(errors, [failure]);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets("a failed branch's line reads the elements' word beside the "
      "retry, never the API's message", (tester) async {
    await tester.pumpWidget(
      _host(
        SearchControl(
          fetch: (input, signal) async => data_schema.SearchResult.fromJson({
            'errors': [
              {
                'target': 'PLACES',
                'code': 'INTERNAL_ERROR',
                'message': 'The places search is unavailable.',
              },
            ],
          }),
          targets: const [data_schema.SearchTarget.places],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.testTextInput.enterText('cha');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump();
    expect(find.text('The search could not be completed.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('unavailable'), findsNothing);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('an engine the app hands tells its failures to its own '
      'configuration, and the list shows the line', (tester) async {
    final failure = StateError('no answer');
    final told = <Object>[];
    final search = SearchEngine(
      configuration: SearchConfiguration(
        fetch: (input, signal) async => throw failure,
        targets: const [data_schema.SearchTarget.places],
        onError: told.add,
      ),
      pause: _noPause,
    );
    addTearDown(search.close);
    final errors = <Object>[];
    await tester.pumpWidget(
      _host(SearchControl(engine: search, onError: errors.add)),
    );
    await _type(tester, 'cha');
    await tester.pump();
    expect(told, [failure]);
    expect(errors, isEmpty);
    expect(find.text('The search could not be completed.'), findsOneWidget);
  });

  testWidgets('the box follows the query the app sets', (tester) async {
    final search = _search();
    addTearDown(search.close);
    await tester.pumpWidget(_host(SearchControl(engine: search)));
    search.setQuery('Chamonix');
    await tester.pump();
    await tester.pump();
    expect(find.text('Chamonix'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Chamonix',
    );
  });

  testWidgets('a control turned off takes no typing and no press', (
    tester,
  ) async {
    final search = _search()..setQuery('cha');
    addTearDown(search.close);
    await tester.pumpWidget(
      _host(SearchControl(engine: search, enabled: false)),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).readOnly,
      isTrue,
    );
    await tester.tap(
      find.bySemanticsLabel('Clear the search'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(search.query, 'cha');
  });

  testWidgets('with animations off a pick jumps onto the row', (tester) async {
    final search = _search();
    final map = MapEngine(mapClient());
    final surface = ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SearchControl(engine: search, map: map),
          ),
        ),
      ),
    );
    await _type(tester, 'cha');
    await tester.tap(find.text('Chamonix', findRichText: true));
    await tester.pump();
    expect(surface.moves.last.motion, CameraMotion.jump);
    expect(surface.moves.last.target.center, _point);
  });

  testWidgets('the clear button and the chips are the touch target across', (
    tester,
  ) async {
    final search = _search();
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(search.close);
    addTearDown(map.close);
    await tester.pumpWidget(_host(SearchControl(engine: search, map: map)));
    await _type(tester, 'cha');
    final clear = tester.getSize(find.bySemanticsLabel('Clear the search'));
    expect(clear.width, greaterThanOrEqualTo(48));
    expect(clear.height, greaterThanOrEqualTo(48));
    for (final chip in ['All', 'Places', 'Search this area only']) {
      final size = tester.getSize(
        find
            .ancestor(of: find.text(chip), matching: find.byType(Semantics))
            .first,
      );
      expect(size.height, greaterThanOrEqualTo(48), reason: chip);
    }
    // The chip itself is drawn 32 high inside its hit area.
    final pill = tester.getSize(
      find
          .ancestor(of: find.text('All'), matching: find.byType(Container))
          .first,
    );
    expect(pill.height, 32);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a hardware keyboard picks a row', (tester) async {
    final search = _search();
    addTearDown(search.close);
    final picked = <SearchRow>[];
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff1c7ed6),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: SearchControl(engine: search, onSelected: picked.add),
        ),
      ),
    );
    await _type(tester, 'cha');
    // From the box: the clear button, the four filters, then the rows.
    for (var step = 0; step < 6; step += 1) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(picked.single.title, 'Tour du Mont Blanc');
  });

  testWidgets('with no engine it asks through the fetch the app hands, its '
      'rows worded by the wording the app hands', (tester) async {
    final asked = <data_schema.SearchInput>[];
    final labels = <SearchLabel>[];
    Future<data_schema.SearchResult> fetch(
      data_schema.SearchInput input,
      AbortSignal signal,
    ) {
      asked.add(input);
      return _answer(input, signal);
    }

    await tester.pumpWidget(
      _host(
        SearchControl(
          fetch: fetch,
          wording: SearchWording(
            resolveLabel: (label) {
              labels.add(label);
              return label.value == 'POPULATED_PLACE' ? 'Ville' : null;
            },
          ),
          targets: const [data_schema.SearchTarget.places],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.testTextInput.enterText('cha');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump();
    expect(asked, isNotEmpty, reason: 'a control with no map asks the fetch');
    expect(find.text('Chamonix', findRichText: true), findsOneWidget);
    expect(find.textContaining('Ville'), findsWidgets);
    expect(
      labels,
      contains(
        const SearchLabel(
          kind: SearchLabelKind.placeCategory,
          value: 'POPULATED_PLACE',
        ),
      ),
    );
    // With no map, nothing confines the search and no toggle shows.
    expect(find.text('Search this area only'), findsNothing);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('the fetch the app hands stands in for the map\'s client', (
    tester,
  ) async {
    var sent = 0;
    final client = mapClient(
      httpClient: MockClient((request) async {
        sent += 1;
        return http.Response('{}', 500);
      }),
    );
    final map = MapEngine(client);
    ScriptedMapSurface(map);
    addTearDown(map.close);
    var fetched = 0;
    await tester.pumpWidget(
      _host(
        SearchControl(
          map: map,
          fetch: (input, signal) {
            fetched += 1;
            return _answer(input, signal);
          },
          targets: const [data_schema.SearchTarget.places],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.testTextInput.enterText('cha');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump();
    expect(fetched, greaterThan(0));
    expect(sent, 0);
    expect(find.text('Chamonix', findRichText: true), findsOneWidget);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('with no engine it asks the Data API through the map\'s client', (
    tester,
  ) async {
    final asked = <Map<String, Object?>>[];
    final client = mapClient(
      httpClient: MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final variables = body['variables'] as Map<String, Object?>? ?? {};
        final input = variables['input'] as Map<String, Object?>? ?? {};
        asked.add(input);
        final places = {
          'places': [
            {
              'category': 'POPULATED_PLACE',
              'label': '',
              'name': 'Chamonix',
              'osm': {
                'id': '1',
                'key': 'place',
                'type': 'NODE',
                'value': 'city',
              },
              'point': _point,
            },
          ],
        };
        return http.Response(
          jsonEncode({
            'data': {
              'search': {'places': places},
            },
          }),
          200,
          headers: const {'content-type': 'application/json'},
        );
      }),
    );
    final map = MapEngine(client);
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(
        SearchControl(
          map: map,
          targets: const [data_schema.SearchTarget.places],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.testTextInput.enterText('cha');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump();
    expect(asked, isNotEmpty);
    expect(find.text('Chamonix', findRichText: true), findsOneWidget);
    // Its own engine starts confined to the visible area of the map.
    expect(find.text('Search this area only'), findsOneWidget);
    await tester.pumpWidget(_host(const SizedBox()));
  });
}
