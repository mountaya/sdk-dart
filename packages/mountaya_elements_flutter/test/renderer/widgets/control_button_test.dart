import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/contracts/map_panel.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/control_button.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/control_stack.dart';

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

ControlButton _button(VoidCallback onTap, {bool enabled = true}) =>
    ControlButton(
      label: 'Zoom in',
      onTap: onTap,
      enabled: enabled,
      face: (color) => ColoredBox(color: color),
    );

void main() {
  testWidgets('48 density-independent pixels across on Android', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_button(() {})));
    expect(tester.getSize(find.byType(ControlButton)), const Size(48, 48));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('44 points across on iOS', (tester) async {
    await tester.pumpWidget(_host(_button(() {})));
    expect(tester.getSize(find.byType(ControlButton)), const Size(44, 44));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a hardware keyboard presses it, Tab, then Enter or Space', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_app(Center(child: _button(() => taps += 1))));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('a stack disabled around it lets no key press it', (
    tester,
  ) async {
    var taps = 0;
    final open = ValueNotifier<MapPanel?>(null);
    addTearDown(open.dispose);
    await tester.pumpWidget(
      _app(
        Center(
          child: ControlStack(
            openPanel: open,
            isEnabled: false,
            child: _button(() => taps += 1),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 0);
  });
}
