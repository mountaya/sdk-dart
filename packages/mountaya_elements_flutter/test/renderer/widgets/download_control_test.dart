import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/download_control.dart';

void main() {
  testWidgets('a press calls the handler, and enabled false refuses it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    Widget control({required bool enabled}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: DownloadControl(onTap: () => taps += 1, enabled: enabled),
      ),
    );
    await tester.pumpWidget(control(enabled: true));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Download')),
      isSemantics(isButton: true, isEnabled: true),
    );
    await tester.tap(find.bySemanticsLabel('Download'));
    expect(taps, 1);

    await tester.pumpWidget(control(enabled: false));
    await tester.tap(find.bySemanticsLabel('Download'), warnIfMissed: false);
    expect(taps, 1);
    semantics.dispose();
  });
}
