import 'package:clock/clock.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart' show Url;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/src/renderer/widgets/layers_panel.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_card.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_segments.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_switch_row.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/time_slider.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/format/rules/locale_date_text.dart'
    show localeMomentText;

/// The rows a redraw of the panel may rebuild of those it leaves as they were: none.
///
/// A panel redraws for a sibling's press and its host's own redraw, and a card or a switch
/// rebuilt for each lays its label out and paints its picture and its marks again for a picture
/// that did not change.
const int panelRowsBudget = 0;

/// Runs [frames] with Flutter's rebuild hook recording the label of each card and switch of the
/// panel rebuilt, once per rebuild, and resets it however [frames] ends.
Future<List<String>> _rowsRebuilt(Future<void> Function() frames) async {
  final rows = <String>[];
  debugOnRebuildDirtyWidget = (element, _) {
    switch (element.widget) {
      case PanelCard(:final label) || PanelSwitchRow(:final label):
        rows.add(label);
    }
  };
  try {
    await frames();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return rows;
}

/// A map the selection drives, recording each command.
final class _Target implements LayersSelectionTarget {
  _Target(this.catalogue);

  final Layers catalogue;
  final List<String> commands = [];

  @override
  String? get terrain => 'topo';

  @override
  Future<Layers> loadLayers() async => catalogue;

  @override
  Future<void> setTerrain([String? slug]) async =>
      commands.add('terrain $slug');

  @override
  Future<void> setOverlay(String slug) async => commands.add('overlay $slug');

  @override
  Future<void> clearOverlay() async => commands.add('clear');

  @override
  Future<void> addEnrichment(String slug) async => commands.add('add $slug');

  @override
  Future<void> removeEnrichment(String slug) async =>
      commands.add('remove $slug');

  @override
  Future<void> setInstant(DateTime? instant) async =>
      commands.add('instant ${instant?.toUtc().toIso8601String() ?? 'none'}');
}

tile_schema.Locales _named(String name) => tile_schema.Locales.fromJson({
  'en': {'name': name},
});

tile_schema.Overlay _overlay(String slug, String name) => tile_schema.Overlay(
  capabilities: const tile_schema.OverlayCapabilities(
    client: tile_schema.OverlaySupportedCapabilities(timestamp: false),
    server: tile_schema.OverlaySupportedCapabilities(timestamp: false),
  ),
  content_type: tile_schema.OverlayContentType.png,
  id: slug,
  locales: _named(name),
  slug: slug,
  sources: const [],
);

tile_schema.Terrain _terrain(String slug, String name) {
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
    locales: _named(name),
    slug: slug,
    variants: tile_schema.TerrainVariants(dark: variant, light: variant),
  );
}

tile_schema.CategoryOverlays _category(
  String slug,
  String name,
  List<tile_schema.Overlay> children,
) => tile_schema.CategoryOverlays(
  id: slug,
  slug: slug,
  locales: _named(name),
  children: children,
);

/// Two terrains, two classic categories, and the enrichments, the points of
/// interest among them.
Layers _catalogue() => tile_schema.Layers(
  elevation: const tile_schema.Elevation(
    id: 'elevation',
    tile_size: tile_schema.ElevationTileSize.size512,
    url: Url('https://tiles.example.invalid/elevation'),
  ),
  itineraries: _overlay('itineraries', 'Itineraries'),
  zones: _overlay('zones', 'Zones'),
  terrains: [
    _terrain('topo', 'Topographic'),
    _terrain('satellite', 'Satellite'),
  ],
  overlays: [
    _category('conditions', 'Conditions', [
      _overlay('slopes', 'Slope'),
      _overlay('snow-depth', 'Snow depth'),
    ]),
    _category('hazards', 'Hazards', [_overlay('avalanche', 'Avalanche risk')]),
    _category('enrichment', 'Enrichment', [
      _overlay('hillshade', 'Hillshade'),
      _overlay('pois', 'Points of interest'),
    ]),
  ],
);

/// The clock the time tests read: 09:26:53.900 UTC on Saturday 14 March 2026.
final DateTime _now = DateTime.utc(2026, 3, 14, 9, 26, 53, 900);

/// The panel over [selection], as a host draws it.
Widget _host(
  LayersSelectionEngine selection, {
  bool Function(String slug)? isLocked,
  void Function(String slug)? onLockedTap,
  ImageProvider<Object>? Function(LayersPanelChoice choice, String slug)?
  thumbnail,
  bool offersTime = false,
  Map<String, String>? strings,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: LayersPanel(
      selection: selection,
      isLocked: isLocked,
      onLockedTap: onLockedTap,
      thumbnail: thumbnail,
      offersTime: offersTime,
      strings: strings,
    ),
  ),
);

/// Lets the selection's catalogue and its states land.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// The text the time slider reads above its track.
String _readout(WidgetTester tester) =>
    tester
        .widget<Text>(
          find
              .descendant(
                of: find.byType(TimeSlider),
                matching: find.byType(Text),
              )
              .first,
        )
        .data ??
    '';

/// The instant [window] places at [stop], which a track holding instants has.
DateTime _at(TimeSliderWindow window, int stop) =>
    window.dateAt(stop) ?? fail('the track holds no instant');

/// Taps the time slider's track where it lets the thumb go on [stop], once
/// the panel scrolled the slider into view.
Future<void> _tapStop(WidgetTester tester, int stop) async {
  await tester.ensureVisible(find.byType(TimeSlider));
  await tester.pump();
  await tester.tapAt(_stopOn(tester, stop));
}

/// Where the time slider's track lets the thumb go on [stop].
Offset _stopOn(WidgetTester tester, int stop) {
  final track = tester.getRect(
    find.descendant(
      of: find.byType(TimeSlider),
      matching: find.byType(CustomPaint),
    ),
  );
  const inset = 10.0;
  return Offset(
    track.left + inset + (track.width - 2 * inset) * stop / 215,
    track.center.dy,
  );
}

/// The moment the readout writes for [instant], in this machine's zone.
String _moment(DateTime instant) => localeMomentText(instant.toLocal(), 'en');

void main() {
  testWidgets('the sections stand in the studio\'s order, the points of '
      'interest left out, and a press drives the map', (tester) async {
    final target = _Target(_catalogue());
    final selection = LayersSelectionEngine(map: target);
    addTearDown(selection.close);
    final locked = <String>[];
    await tester.pumpWidget(
      _host(
        selection,
        isLocked: (slug) => slug == 'snow-depth',
        onLockedTap: locked.add,
      ),
    );
    await _settle(tester);
    for (final text in [
      'Base map',
      'Topographic',
      'Satellite',
      'Enrichment',
      'Hillshade',
      'Overlays',
      'Conditions',
      'Hazards',
      'Slope',
      'Snow depth',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Points of interest'), findsNothing);
    expect(find.text('Time'), findsNothing, reason: 'no time is offered');
    final headings = [
      for (final heading in ['Base map', 'Enrichment', 'Overlays'])
        tester.getTopLeft(find.text(heading)).dy,
    ];
    expect(headings, orderedEquals([...headings]..sort()));
    expect(find.byType(PanelCard), findsNWidgets(4));
    expect(find.byType(PanelSwitchRow), findsOneWidget);
    expect(find.byType(PanelSegments), findsOneWidget);

    await tester.tap(find.text('Satellite'));
    await tester.tap(find.text('Slope'));
    await tester.tap(find.text('Hillshade'));
    await tester.tap(find.text('Snow depth'));
    await _settle(tester);
    expect(target.commands, [
      'terrain satellite',
      'overlay slopes',
      'add hillshade',
    ]);
    expect(locked, ['snow-depth']);
    expect(selection.state.terrain, 'satellite');
    expect(selection.state.overlay, 'slopes');
    expect(selection.state.enrichments, ['hillshade']);
  });

  testWidgets('a card and a switch read as what they are, selected and on', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final target = _Target(_catalogue());
    final selection = LayersSelectionEngine(map: target);
    addTearDown(selection.close);
    await tester.pumpWidget(
      _host(selection, isLocked: (slug) => slug == 'snow-depth'),
    );
    await _settle(tester);
    selection.toggleEnrichment('hillshade');
    await _settle(tester);
    expect(
      tester.getSemantics(find.widgetWithText(PanelCard, 'Topographic')),
      isSemantics(
        label: 'Topographic',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.widgetWithText(PanelCard, 'Snow depth')),
      isSemantics(label: 'Snow depth, Locked', isSelected: false),
    );
    expect(
      tester.getSemantics(find.byType(PanelSwitchRow)),
      isSemantics(
        label: 'Hillshade',
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
      ),
    );
    for (final finder in [
      find.widgetWithText(PanelCard, 'Satellite'),
      find.byType(PanelSwitchRow),
    ]) {
      expect(
        tester.getSize(finder).height,
        greaterThanOrEqualTo(48),
        reason: 'the platform\'s touch target',
      );
    }
    semantics.dispose();
  });

  testWidgets('the overlays open on the selected overlay\'s category and keep '
      'the reader\'s own pick while the panel lives', (tester) async {
    final target = _Target(_catalogue());
    final selection = LayersSelectionEngine(map: target);
    addTearDown(selection.close);
    selection.setOverlay('avalanche');
    await tester.pumpWidget(_host(selection));
    await _settle(tester);
    expect(find.text('Avalanche risk'), findsOneWidget);
    expect(find.text('Slope'), findsNothing);

    await tester.tap(find.text('Conditions'));
    await _settle(tester);
    expect(find.text('Slope'), findsOneWidget);
    expect(find.text('Avalanche risk'), findsNothing);
    expect(
      tester.getSemantics(find.text('Conditions')),
      isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
    );

    // An overlay of the other category drawn from elsewhere leaves the pick.
    selection.setOverlay('avalanche');
    selection.setOverlay('avalanche');
    await _settle(tester);
    expect(selection.state.overlay, 'avalanche');
    expect(find.text('Slope'), findsOneWidget);
    expect(target.commands, contains('overlay avalanche'));
  });

  testWidgets('a card shows the picture the host hands, and its name alone '
      'where it hands none', (tester) async {
    final target = _Target(_catalogue());
    final selection = LayersSelectionEngine(map: target);
    addTearDown(selection.close);
    final asked = <(LayersPanelChoice, String)>[];
    final picture = MemoryImage(Uint8List(0));
    await tester.pumpWidget(
      _host(
        selection,
        thumbnail: (choice, slug) {
          asked.add((choice, slug));
          return slug == 'topo' || slug == 'slopes' ? picture : null;
        },
      ),
    );
    await _settle(tester);
    expect(
      find.descendant(
        of: find.widgetWithText(PanelCard, 'Topographic'),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(PanelCard, 'Satellite'),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byType(Image), findsNWidgets(2));
    expect(
      asked.toSet(),
      containsAll([
        (LayersPanelChoice.terrain, 'topo'),
        (LayersPanelChoice.overlay, 'slopes'),
      ]),
    );
    expect(
      asked.where((ask) => ask.$1 == LayersPanelChoice.enrichment),
      isEmpty,
      reason: 'a switch shows no picture',
    );
  });

  testWidgets('the time stands last where the host offers it, its ticks and '
      'its caption the scope\'s words, its thumb at now with none pinned', (
    tester,
  ) async {
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      expect(
        tester.getTopLeft(find.text('Time')).dy,
        greaterThan(tester.getTopLeft(find.text('Overlays')).dy),
      );
      expect(
        find.text(
          'Choose the time for time-aware layers. Times shown in your local '
          'time zone.',
        ),
        findsOneWidget,
      );
      for (final label in ['-2d', 'Now', '+2d', '+5d']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(_readout(tester), '${_moment(_now)} · Now');
      expect(target.commands, isEmpty);
    });
  });

  testWidgets('a tap, a drag and an arrow key pin the stop they let the thumb '
      'go on, and a release on now pins none', (tester) async {
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      final window = timeSliderWindow(_now);

      await _tapStop(tester, 77);
      await _settle(tester);
      expect(selection.state.instant, window.dateAt(77));
      expect(_readout(tester), '${_moment(_at(window, 77))} · in 6 hours');

      // A drag reads the stop it holds, and pins it once let go.
      final drag = await tester.startGesture(_stopOn(tester, 77));
      await drag.moveTo(_stopOn(tester, 100));
      await drag.moveTo(_stopOn(tester, 119));
      await tester.pump();
      expect(_readout(tester), '${_moment(_at(window, 119))} · in 2 days');
      expect(selection.state.instant, window.dateAt(77));
      await drag.up();
      await _settle(tester);
      expect(selection.state.instant, window.dateAt(119));

      final focus = Focus.of(
        tester.element(
          find.descendant(
            of: find.byType(TimeSlider),
            matching: find.byType(GestureDetector),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(selection.state.instant, window.dateAt(120));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester);
      expect(selection.state.instant, window.dateAt(118));

      // A touch as the keyboard's focus stands on the slider flips its
      // highlight, which takes the ring off in the frame it lands in, and
      // the press still lands once the finger lifts.
      await tester.ensureVisible(find.byType(TimeSlider));
      await tester.pump();
      final press = await tester.startGesture(_stopOn(tester, 71));
      await tester.pump();
      await press.up();
      await _settle(tester);
      expect(selection.state.instant, isNull);
      expect(target.commands, [
        'instant 2026-03-14T15:26:53.900Z',
        'instant 2026-03-16T09:26:53.900Z',
        'instant 2026-03-16T10:26:53.900Z',
        'instant 2026-03-16T09:26:53.900Z',
        'instant 2026-03-16T08:26:53.900Z',
        'instant none',
      ]);
    });
  });

  testWidgets('the slider reads as an adjustable value, its readout its value '
      'text, at the platform\'s touch target', (tester) async {
    final semantics = tester.ensureSemantics();
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      final window = timeSliderWindow(_now);
      expect(
        tester.getSemantics(find.byType(TimeSlider)),
        isSemantics(
          isSlider: true,
          isEnabled: true,
          label: 'Time',
          value: '${_moment(_now)} · Now',
          increasedValue: '${_moment(_at(window, 72))} · in 1 hour',
          decreasedValue: '${_moment(_at(window, 70))} · 1 hour ago',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      final slider = tester.getSemantics(find.byType(TimeSlider));
      slider.owner?.performAction(slider.id, SemanticsAction.increase);
      await _settle(tester);
      expect(selection.state.instant, window.dateAt(72));
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(TimeSlider),
                matching: find.byType(CustomPaint),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
    });
    semantics.dispose();
  });

  testWidgets('the keyboard\'s word stands in the caption once a hardware '
      'keyboard is in use, and a ring stands around the slider it focuses', (
    tester,
  ) async {
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      expect(find.textContaining('Use ← →'), findsNothing);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pump();
      expect(
        find.text(
          'Choose the time for time-aware layers. Use ← → to adjust by the '
          'hour. Times shown in your local time zone.',
        ),
        findsOneWidget,
      );
      final ring = find.descendant(
        of: find.byType(TimeSlider),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.position == DecorationPosition.foreground &&
              switch (widget.decoration) {
                BoxDecoration(border: _?) => true,
                _ => false,
              },
        ),
      );
      expect(ring, findsNothing);
      Focus.of(
        tester.element(
          find.descendant(
            of: find.byType(TimeSlider),
            matching: find.byType(GestureDetector),
          ),
        ),
      ).requestFocus();
      await tester.pump();
      expect(ring, findsOneWidget);
    });
  });

  testWidgets('the window follows the clock each time the panel draws, and a '
      'clock past the instants a DateTime holds holds the slider', (
    tester,
  ) async {
    final target = _Target(_catalogue());
    final selection = LayersSelectionEngine(map: target);
    addTearDown(selection.close);
    final pin = _now.add(const Duration(hours: 6));
    selection.setInstant(pin);
    await withClock(Clock.fixed(_now), () async {
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      expect(_readout(tester), '${_moment(pin)} · in 6 hours');
    });
    await withClock(Clock.fixed(pin), () async {
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      expect(_readout(tester), '${_moment(pin)} · Now');
    });
    final last = DateTime.fromMillisecondsSinceEpoch(
      8640000000000000,
      isUtc: true,
    );
    await withClock(Clock.fixed(last), () async {
      await tester.pumpWidget(_host(selection, offersTime: true));
      await _settle(tester);
      expect(
        find.text(
          'The current time could not be read, so the time can\'t be changed.',
        ),
        findsOneWidget,
      );
      expect(_readout(tester), 'Now');
      final commands = target.commands.length;
      await _tapStop(tester, 100);
      await _settle(tester);
      expect(target.commands, hasLength(commands));
      expect(selection.state.instant, pin);
    });
  });

  testWidgets('a word the host names stands in place of the scope\'s, a '
      'counted one taking its count', (tester) async {
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      selection.setInstant(_now.add(const Duration(hours: 3)));
      await tester.pumpWidget(
        _host(
          selection,
          offersTime: true,
          strings: {
            'layers.time': 'Moment',
            'layers.timeHoursAhead': 'dans {count} h',
            'layers.overlays': 'Surcouches',
          },
        ),
      );
      await _settle(tester);
      expect(find.text('Moment'), findsOneWidget);
      expect(find.text('Surcouches'), findsOneWidget);
      expect(_readout(tester), endsWith(' · dans 3 h'));
    });
  });

  testWidgets('hot-path budget panel-rows: a sibling\'s press and the host\'s '
      'own redraw rebuild at most panelRowsBudget rows of the layers panel '
      'they leave as they were', (tester) async {
    await withClock(Clock.fixed(_now), () async {
      final target = _Target(_catalogue());
      final selection = LayersSelectionEngine(map: target);
      addTearDown(selection.close);
      final locked = <String>[];
      // The host hands closures of its own at each of its redraws, as an app writing them
      // inline does.
      Widget host(String generation) => _host(
        selection,
        isLocked: (slug) => slug == 'snow-depth',
        onLockedTap: (slug) => locked.add('$generation $slug'),
        thumbnail: (choice, slug) => null,
        offersTime: true,
      );
      await tester.pumpWidget(host('first'));
      await _settle(tester);

      // A press turns one enrichment on: that switch changes, and every other row stays as
      // it was.
      final pressed = await _rowsRebuilt(() async {
        await tester.tap(find.text('Hillshade'));
        await _settle(tester);
      });
      // A press picks another base map: the two cards whose tick moves change, and no other.
      final picked = await _rowsRebuilt(() async {
        await tester.tap(find.text('Satellite'));
        await _settle(tester);
      });
      // A release of the time slider pins an instant, which changes no row.
      final pinned = await _rowsRebuilt(() async {
        await _tapStop(tester, 90);
        await _settle(tester);
      });
      // The host draws again with closures of its own, and a press reaches those.
      final redrawn = await _rowsRebuilt(() async {
        await tester.pumpWidget(host('second'));
        await tester.pump();
      });
      await tester.tap(find.text('Snow depth'));
      await tester.pump();

      // The control: each press drove the map and redrew the rows it changed, and the press
      // after the host's redraw reached the closure it handed then.
      expect(target.commands, [
        'add hillshade',
        'terrain satellite',
        'instant 2026-03-15T04:26:53.900Z',
      ]);
      expect(pressed, ['Hillshade']);
      expect(picked..sort(), ['Satellite', 'Topographic']);
      expect(locked, ['second snow-depth']);
      expect(
        pinned,
        hasLength(panelRowsBudget),
        reason: 'rows rebuilt by a release of the time slider',
      );
      expect(
        redrawn,
        hasLength(panelRowsBudget),
        reason: 'rows rebuilt by the host\'s redraw, which changed none',
      );
    });
  });
}
