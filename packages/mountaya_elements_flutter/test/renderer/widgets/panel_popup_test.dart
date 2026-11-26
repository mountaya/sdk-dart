import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_popup.dart';

/// A host showing a popup under a node holding [returnFocus] once it is opened.
final class _Host extends StatefulWidget {
  const _Host({required this.returnFocus, required this.closed});

  final FocusNode returnFocus;
  final List<String> closed;

  @override
  State<_Host> createState() => _HostState();
}

final class _HostState extends State<_Host> {
  bool open = false;

  /// Opens the popup.
  void show() => setState(() => open = true);

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Column(
      children: [
        Focus(focusNode: widget.returnFocus, child: const SizedBox(height: 20)),
        if (open)
          PanelPopup(
            label: 'Layers',
            returnFocus: widget.returnFocus,
            onClosed: () {
              widget.closed.add('escape');
              setState(() => open = false);
            },
            child: const Text('Base map'),
          ),
      ],
    ),
  );
}

void main() {
  testWidgets('a named route the focus moves into, which Escape closes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final returnFocus = FocusNode(debugLabel: 'opener');
    addTearDown(returnFocus.dispose);
    final closed = <String>[];
    await tester.pumpWidget(_Host(returnFocus: returnFocus, closed: closed));
    returnFocus.requestFocus();
    await tester.pump();
    tester.state<_HostState>(find.byType(_Host)).show();
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Layers')),
      isSemantics(label: 'Layers', scopesRoute: true, namesRoute: true),
    );
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PanelPopup');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    expect(closed, ['escape']);
    expect(find.byType(PanelPopup), findsNothing);
    expect(FocusManager.instance.primaryFocus, returnFocus);
    semantics.dispose();
  });

  testWidgets('the platform\'s back closes the popup opened last alone, and '
      'tells the app\'s own PopScope nothing', (tester) async {
    final closed = <String>[];
    final popInvoked = <bool>[];
    final open = {'layers', 'credits'};
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff1c7ed6),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: PopScope<Object?>(
          onPopInvokedWithResult: (didPop, _) => popInvoked.add(didPop),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  for (final name in ['layers', 'credits'])
                    if (open.contains(name))
                      PanelPopup(
                        label: name,
                        onClosed: () {
                          closed.add(name);
                          setState(() => open.remove(name));
                        },
                        child: Text('$name panel'),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    Future<void> back() async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
        (_) {},
      );
      await tester.pump();
      await tester.pump();
    }

    await back();
    expect(closed, ['credits'], reason: 'the popup opened last closes first');
    expect(find.text('layers panel'), findsOneWidget);
    await back();
    expect(closed, ['credits', 'layers']);
    expect(find.byType(PanelPopup), findsNothing);
    expect(popInvoked, isEmpty, reason: 'the app\'s PopScope is told nothing');
  });

  testWidgets('what stands behind an open popup is left out of what assistive '
      'technologies read', (tester) async {
    final semantics = tester.ensureSemantics();
    Widget host({required bool open}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const Text('Behind'),
          if (open)
            PanelPopup(
              label: 'Layers',
              onClosed: () {},
              child: const Text('Base map'),
            ),
        ],
      ),
    );
    List<String> read() => [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty) node.label,
    ];
    await tester.pumpWidget(host(open: false));
    expect(read(), ['Behind']);
    await tester.pumpWidget(host(open: true));
    await tester.pump();
    expect(read(), ['Base map']);
    semantics.dispose();
  });
}
