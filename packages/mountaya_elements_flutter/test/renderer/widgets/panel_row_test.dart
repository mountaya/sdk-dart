import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_row.dart';

Widget _row(VoidCallback onTap) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 240,
      child: PanelRow(label: 'Huts', isChecked: false, onTap: onTap),
    ),
  ),
);

void main() {
  testWidgets('the touch target high on Android', (tester) async {
    await tester.pumpWidget(_row(() {}));
    expect(tester.getSize(find.byType(PanelRow)).height, 48);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the touch target high on iOS', (tester) async {
    await tester.pumpWidget(_row(() {}));
    expect(tester.getSize(find.byType(PanelRow)).height, 44);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a hardware keyboard presses it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff1c7ed6),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: _row(() => taps += 1),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 1);
  });
}
