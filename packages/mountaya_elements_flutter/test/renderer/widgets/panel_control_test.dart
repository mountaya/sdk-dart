import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show watermarkClearance;
import 'package:mountaya_elements_flutter/src/renderer/contracts/map_panel.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_control.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_popup.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_row.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_surface.dart';

/// The toggle named [label]: the button, where the panel it opens is a route of the same name.
Finder _toggle(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.button == true &&
      widget.properties.label == label,
);

/// A map's corner in an app with a route, holding the filters' control over a panel of two rows.
Widget _app({List<String>? pressed}) => WidgetsApp(
  color: const Color(0xff1c7ed6),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Align(
    alignment: Alignment.topRight,
    child: PanelControl(
      panel: const MapPanel('filters'),
      label: 'Filters',
      glyph: 'controls',
      child: SizedBox(
        width: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PanelRow(
              label: 'Huts',
              isChecked: false,
              onTap: () => pressed?.add('Huts'),
            ),
            PanelRow(
              label: 'Springs',
              isChecked: false,
              onTap: () => pressed?.add('Springs'),
            ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a press opens the panel beside it, a press outside closes it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: TapRegionSurface(
          child: Overlay(
            initialEntries: [
              // What the map is under the controls: a press lands on it.
              OverlayEntry(
                builder: (_) => const ColoredBox(color: Color(0xffeeeeee)),
              ),
              OverlayEntry(
                builder: (_) => const Align(
                  alignment: Alignment.topRight,
                  child: PanelControl(
                    panel: MapPanel('filters'),
                    label: 'Filters',
                    glyph: 'controls',
                    child: Text('Only open huts'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Only open huts'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Filters'));
    await tester.pump();
    expect(find.text('Only open huts'), findsOneWidget);
    // The toggle states it is held; the open popup leaves what stands behind
    // it, the toggle included, out of what assistive technologies read.
    expect(
      tester.widget<Semantics>(_toggle('Filters')).properties.selected,
      isTrue,
    );
    // The panel opens toward the inside of the screen, left of the toggle,
    // top-aligned with it where the window has room below.
    expect(
      tester.getTopRight(find.text('Only open huts')).dx,
      lessThan(tester.getTopLeft(_toggle('Filters')).dx),
    );
    expect(
      tester.getTopLeft(find.text('Only open huts')).dy,
      tester.getTopLeft(_toggle('Filters')).dy,
    );

    await tester.tapAt(const Offset(20, 500));
    await tester.pump();
    expect(find.text('Only open huts'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a panel opened low on a short window stays inside it: no taller '
      'than the window, its rows scrolling, risen to end at its bottom', (
    tester,
  ) async {
    // A phone on its side: a window 300 logical pixels high, less than the
    // 420 a panel is capped at.
    tester.view
      ..physicalSize = const Size(800, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final pressed = <int>[];
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff1c7ed6),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Align(
          alignment: Alignment.bottomRight,
          child: PanelControl(
            panel: const MapPanel('filters'),
            label: 'Filters',
            glyph: 'controls',
            child: PanelSurface(
              children: [
                for (var index = 0; index < 30; index += 1)
                  PanelRow(
                    label: 'Row $index',
                    isChecked: false,
                    onTap: () => pressed.add(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(_toggle('Filters'));
    await tester.pump();
    await tester.pump();

    final panel = tester.getRect(find.byType(PanelSurface));
    expect(panel.height, 300);
    expect(panel.top, 0);
    expect(panel.bottom, 300);
    // Still beside its toggle, toward the inside of the window.
    expect(panel.right, lessThan(tester.getTopLeft(_toggle('Filters')).dx));
    // Its rows scroll inside it, so the last is reached and pressed.
    await tester.scrollUntilVisible(
      find.text('Row 29'),
      120,
      scrollable: find.descendant(
        of: find.byType(PanelSurface),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Row 29'));
    await tester.pump();
    expect(pressed, [29]);
    expect(tester.getRect(find.text('Row 29')).bottom, lessThanOrEqualTo(300));
  });

  testWidgets('on its own, outside any stack, its panel keeps to the safe area '
      "of the overlay it opens in and clear of the watermark's frame, held as "
      'a waiting read holds it', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34)
      ..padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: TapRegionSurface(
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: PanelControl(
                      panel: const MapPanel('filters'),
                      label: 'Filters',
                      glyph: 'controls',
                      child: PanelSurface(
                        children: [
                          PanelRow(
                            label: 'Huts',
                            isChecked: false,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(_toggle('Filters'));
    await tester.pump();
    await tester.pump();

    // The toggle stands in the overlay's left half, so its panel opens to its
    // right, across the frame: it stands below the frame, never beside it.
    final panel = tester.getRect(find.byType(PanelSurface));
    expect(panel.left, greaterThan(tester.getTopRight(_toggle('Filters')).dx));
    expect(panel.top, greaterThanOrEqualTo(47 + watermarkClearance - 1e-9));
    expect(panel.bottom, lessThanOrEqualTo(600 - 34));
  });

  testWidgets('on its own, its panel keeps the bars\' inset while the '
      'on-screen keyboard stands, the keyboard neither adding to the safe area '
      'nor shrinking it', (tester) async {
    const bars = FakeViewPadding(top: 47, bottom: 34);
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1
      ..viewPadding = bars
      ..padding = bars;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: TapRegionSurface(
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: PanelControl(
                      panel: const MapPanel('filters'),
                      label: 'Filters',
                      glyph: 'controls',
                      child: PanelSurface(
                        children: [
                          for (var index = 0; index < 30; index += 1)
                            PanelRow(
                              label: 'Row $index',
                              isChecked: false,
                              onTap: () {},
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    Future<Rect> open() async {
      await tester.tap(_toggle('Filters'));
      await tester.pump();
      await tester.pump();
      return tester.getRect(find.byType(PanelSurface));
    }

    Future<void> close() async {
      await tester.tap(_toggle('Filters'));
      await tester.pump();
      await tester.pump();
    }

    // Its rows reach past the window, so the panel is offered the room down
    // to the home indicator and no further.
    final panel = await open();
    expect(panel.bottom, 600 - 34);
    await close();

    // A keyboard 300 high covers the home indicator, so the view's padding
    // reads no inset at the bottom while it stands, as `dart:ui` derives it
    // on a device: the panel opened again stands where it stood.
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: 300)
      ..padding = const FakeViewPadding(top: 47);
    await tester.pump();
    expect(await open(), panel);
  });

  testWidgets('with no overlay above it the panel is drawn under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: PanelControl(
            panel: MapPanel('filters'),
            label: 'Filters',
            glyph: 'controls',
            child: Text('Only open huts'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PanelControl));
    await tester.pump();
    expect(find.text('Only open huts'), findsOneWidget);
  });

  testWidgets('the open panel is a route named for its toggle, focus inside', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await tester.tap(_toggle('Filters'));
    await tester.pump();
    await tester.pump();
    final route = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.namesRoute == true,
    );
    expect(
      tester.getSemantics(route),
      isSemantics(label: 'Filters', scopesRoute: true, namesRoute: true),
    );
    final focused = FocusManager.instance.primaryFocus;
    expect(focused, isNotNull);
    expect(
      focused?.ancestors.any((node) => node.debugLabel == 'PanelPopup') ==
              true ||
          focused?.debugLabel == 'PanelPopup',
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets(
    'Escape closes the panel and hands the focus back to its toggle',
    (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(_app(pressed: pressed));
      // Tab moves the focus onto the toggle, and Enter opens its panel.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'PanelToggle');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
      expect(find.byType(PanelPopup), findsOneWidget);
      // Inside the panel, Tab walks its rows and Space presses one.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, ['Huts']);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(PanelPopup), findsNothing);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'PanelToggle');
    },
  );

  testWidgets('the platform\'s back closes the panel, not the screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(_toggle('Filters'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(PanelPopup), findsOneWidget);
    final handled = await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump();
    expect(handled, isTrue);
    expect(find.byType(PanelPopup), findsNothing);
    expect(find.byType(PanelControl), findsOneWidget);
  });
}
