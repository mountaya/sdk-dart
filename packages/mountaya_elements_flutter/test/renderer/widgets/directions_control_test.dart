import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/directions_control.dart';

void main() {
  testWidgets('a press calls the handler, in the words it is handed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: DirectionsControl(
            onTap: () => taps += 1,
            strings: const {'controls.directions': 'Itinéraire'},
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Itinéraire'));
    expect(taps, 1);
    semantics.dispose();
  });
}
