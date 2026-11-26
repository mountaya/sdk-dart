import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/token_color.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/mountaya_scope.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/tap_target.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(child: child),
);

/// An app's page around [child], carrying the app's keyboard bindings, Tab moving the focus.
Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xff1c7ed6),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: child,
);

/// The ring a target draws while the keyboard's focus stands on it, or `null` for none.
BoxDecoration? _ring(WidgetTester tester) {
  final rings = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(TapTarget),
          matching: find.byType(DecoratedBox),
        ),
      )
      .where((box) => box.position == DecorationPosition.foreground);
  return rings.isEmpty ? null : rings.single.decoration as BoxDecoration;
}

void main() {
  testWidgets('its hit area is at least its least size, its drawing kept', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        TapTarget(
          onTap: () => taps += 1,
          minSize: const Size(48, 48),
          child: const SizedBox(width: 20, height: 32),
        ),
      ),
    );
    expect(tester.getSize(find.byType(TapTarget)), const Size(48, 48));
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(TapTarget),
          matching: find.byWidgetPredicate(
            (widget) => widget is SizedBox && widget.width == 20,
          ),
        ),
      ),
      const Size(20, 32),
    );
    // A tap past the drawing, inside the hit area, presses it.
    final area = tester.getRect(find.byType(TapTarget));
    await tester.tapAt(area.topLeft + const Offset(2, 2));
    expect(taps, 1);
  });

  testWidgets(
    'Enter and Space press it, and a ring stands while it holds focus',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: TapTarget(
              onTap: () => taps += 1,
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      );
      expect(_ring(tester), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ring = _ring(tester);
      expect(
        (ring?.border as Border?)?.top.color,
        tokenColor(ElementTokens.standard.focusRing, ThemeScheme.light),
      );
      expect((ring?.border as Border?)?.top.width, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    },
  );

  testWidgets('the ring is the focus-ring token under the scheme in force', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        MountayaScope(
          scheme: ThemeScheme.dark,
          child: Center(
            child: TapTarget(
              onTap: () {},
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final color = (_ring(tester)?.border as Border?)?.top.color;
    expect(
      color,
      tokenColor(ElementTokens.standard.focusRing, ThemeScheme.dark),
    );
    expect(
      color,
      isNot(
        tokenColor(ElementTokens.standard.controlBgHover, ThemeScheme.dark),
      ),
    );
  });

  testWidgets('focus a pointer gives draws no ring, and a key draws it', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      _app(
        Center(
          child: TapTarget(
            onTap: () {},
            focusNode: node,
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );
    // A finger puts Flutter's focus highlight in its touch mode, where focus
    // shows nothing.
    await tester.tap(find.byType(TapTarget));
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isTrue);
    expect(_ring(tester), isNull);
    // A key puts it back in its traditional mode, where the focus held shows.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(_ring(tester), isNotNull);
  });

  testWidgets('disabled, it is neither pressed nor focused', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Center(
          child: TapTarget(
            onTap: () => taps += 1,
            enabled: false,
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TapTarget), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 0);
    expect(_ring(tester), isNull);
  });
}
