import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/pointed_row.dart';

Widget _rows(ValueNotifier<String?> pointed, List<String> pressed) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final key in ['a', 'b', 'c'])
            PointedRow(
              key: ValueKey(key),
              rowKey: key,
              pointed: pointed,
              onTap: () => pressed.add(key),
              onHover: (_) {},
              child: Text(key),
            ),
        ],
      ),
    );

void main() {
  testWidgets('a row draws again alone as it comes to be pointed at', (
    tester,
  ) async {
    final pointed = ValueNotifier<String?>(null);
    addTearDown(pointed.dispose);
    await tester.pumpWidget(_rows(pointed, []));
    final rebuilt = <String>[];
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget case PointedRow(:final rowKey)) rebuilt.add(rowKey);
      if (element.widget case Text(:final data?)) rebuilt.add('text $data');
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    pointed.value = 'a';
    await tester.pump();
    expect(rebuilt, ['a']);
    rebuilt.clear();
    pointed.value = 'b';
    await tester.pump();
    expect(rebuilt..sort(), ['a', 'b']);
  });

  testWidgets('the row of the key pointed at is selected, the others not', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final pointed = ValueNotifier<String?>('b');
    addTearDown(pointed.dispose);
    await tester.pumpWidget(_rows(pointed, []));
    expect(tester.getSemantics(find.text('b')), isSemantics(isSelected: true));
    expect(tester.getSemantics(find.text('a')), isSemantics(isSelected: false));
    semantics.dispose();
  });

  testWidgets('a hardware keyboard presses a row', (tester) async {
    final pointed = ValueNotifier<String?>(null);
    addTearDown(pointed.dispose);
    final pressed = <String>[];
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff1c7ed6),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: _rows(pointed, pressed),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, ['b']);
  });

  testWidgets('the platform\'s touch target high', (tester) async {
    final pointed = ValueNotifier<String?>(null);
    addTearDown(pointed.dispose);
    await tester.pumpWidget(_rows(pointed, []));
    expect(
      tester.getSize(find.byKey(const ValueKey('a'))).height,
      defaultTargetPlatform == TargetPlatform.iOS ? 44 : 48,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a row that goes while a pointer stands over it tells it let go '
      'once the frame is built', (tester) async {
    final pointed = ValueNotifier<String?>(null);
    addTearDown(pointed.dispose);
    final told = <(String, bool)>[];
    Widget rows(List<String> keys) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final key in keys)
            PointedRow(
              key: ValueKey(key),
              rowKey: key,
              pointed: pointed,
              onTap: () {},
              onHover: (isOver) => told.add((key, isOver)),
              child: Text(key),
            ),
        ],
      ),
    );
    await tester.pumpWidget(rows(['a', 'b']));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(790, 590));
    await mouse.moveTo(tester.getCenter(find.text('b')));
    await tester.pump();
    expect(told, [('b', true)]);

    await tester.pumpWidget(rows(['a']));
    expect(told, [('b', true), ('b', false)]);
    // The row let go of is not told again.
    await tester.pump();
    expect(told, hasLength(2));
  });
}
