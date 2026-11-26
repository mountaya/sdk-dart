import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/safe_area_builder.dart';

/// The window's bars: a status bar 47 high and a home indicator 34 high.
const FakeViewPadding _bars = FakeViewPadding(top: 47, bottom: 34);

/// Has the window 800 by 600 logical pixels report [_bars] as the operating
/// system reports them, through the view's own `viewPadding`, with no
/// keyboard standing, so its `padding` is the same.
void _reportInsets(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1
    ..viewPadding = _bars
    ..viewInsets = FakeViewPadding.zero
    ..padding = _bars;
  addTearDown(tester.view.reset);
}

/// A box 800 by 300 building its safe area into [built] and telling each
/// place it is measured at to [measured].
Widget _box(List<Rect> built, List<(Rect, Rect)> measured) => SizedBox(
  width: 800,
  height: 300,
  child: SafeAreaBuilder(
    onMeasured: (box, safeArea) => measured.add((box, safeArea)),
    builder: (context, safeArea) {
      built.add(safeArea);
      return const SizedBox.expand();
    },
  ),
);

Widget _host(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

void main() {
  testWidgets('a box drawn under the status bar starts its safe area below '
      'it, and tells where it stands', (tester) async {
    _reportInsets(tester);
    final built = <Rect>[];
    final measured = <(Rect, Rect)>[];
    await tester.pumpWidget(
      _host(Align(alignment: Alignment.topLeft, child: _box(built, measured))),
    );
    // The first frame is the whole box, until it is measured.
    expect(built.last, const Rect.fromLTWH(0, 0, 800, 300));
    await tester.pump();
    expect(built.last, const Rect.fromLTRB(0, 47, 800, 300));
    expect(measured, [
      (
        const Rect.fromLTWH(0, 0, 800, 300),
        const Rect.fromLTRB(0, 47, 800, 300),
      ),
    ]);
    // A frame that moves nothing tells nothing again.
    await tester.pump();
    expect(measured, hasLength(1));
  });

  testWidgets('a scroll view moving the box is read, with no layout of the '
      "box's own", (tester) async {
    _reportInsets(tester);
    final built = <Rect>[];
    final measured = <(Rect, Rect)>[];
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _host(
        SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              const SizedBox(height: 200),
              _box(built, measured),
              const SizedBox(height: 600),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(built.last.top, 0);

    scroll.jumpTo(180);
    await tester.pump();
    await tester.pump();
    expect(built.last.top, 47 - 20);
    expect(measured.last.$1.top, 20);
  });

  testWidgets('a sheet sliding the box is read, with no layout of the '
      "box's own", (tester) async {
    _reportInsets(tester);
    final built = <Rect>[];
    final measured = <(Rect, Rect)>[];
    final top = ValueNotifier<double>(300);
    addTearDown(top.dispose);
    await tester.pumpWidget(
      _host(
        ValueListenableBuilder<double>(
          valueListenable: top,
          // The box is the one child the slide hands on, so it is neither
          // built nor laid out again as the sheet moves.
          child: _box(built, measured),
          builder: (context, offset, child) => Stack(
            children: [
              Positioned(
                left: 0,
                top: offset,
                width: 800,
                height: 300,
                child: child ?? const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(built.last.top, 0);

    top.value = 10;
    await tester.pump();
    await tester.pump();
    expect(built.last.top, 47 - 10);
    expect(measured.last.$1.top, 10);
  });

  testWidgets('a transform moving the box is read, with no layout of the '
      "box's own", (tester) async {
    _reportInsets(tester);
    final built = <Rect>[];
    final measured = <(Rect, Rect)>[];
    final shift = ValueNotifier<double>(200);
    addTearDown(shift.dispose);
    await tester.pumpWidget(
      _host(
        Align(
          alignment: Alignment.topLeft,
          child: ValueListenableBuilder<double>(
            valueListenable: shift,
            child: _box(built, measured),
            builder: (context, dy, child) =>
                Transform.translate(offset: Offset(0, dy), child: child),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(built.last.top, 0);

    shift.value = 5;
    await tester.pump();
    await tester.pump();
    expect(built.last.top, 47 - 5);
    expect(measured.last.$1.top, 5);
  });

  testWidgets('the on-screen keyboard neither adds to the safe area nor '
      'shrinks it', (tester) async {
    _reportInsets(tester);
    final built = <Rect>[];
    final measured = <(Rect, Rect)>[];
    await tester.pumpWidget(
      _host(
        Align(alignment: Alignment.bottomLeft, child: _box(built, measured)),
      ),
    );
    await tester.pump();
    expect(built.last, const Rect.fromLTRB(0, 0, 800, 300 - 34));

    // A keyboard 250 high covers the home indicator, so the view's padding
    // reads no inset at the bottom while it stands, as `dart:ui` derives it
    // on a device: the safe area keeps the bar's inset all the same.
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: 250)
      ..padding = const FakeViewPadding(top: 47);
    await tester.pump();
    await tester.pump();
    expect(built.last, const Rect.fromLTRB(0, 0, 800, 300 - 34));
    expect(measured, hasLength(1));
  });

  testWidgets('a still screen asks for no frame', (tester) async {
    _reportInsets(tester);
    await tester.pumpWidget(_host(_box([], [])));
    await tester.pump();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
