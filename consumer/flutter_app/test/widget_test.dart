import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_consumer_app/main.dart';

void main() {
  testWidgets('the app draws a distance computed through the pure packages', (
    tester,
  ) async {
    await tester.pumpWidget(const ConsumerApp());
    expect(find.textContaining(' m'), findsOneWidget);
  });
}
