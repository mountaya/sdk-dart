import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('the card stands beside the cursor, toward the chart\'s middle', () {
    expect(readoutCardCentre(100, 400), 170);
    expect(readoutCardCentre(300, 400), 230);
  });

  test('the card stays inside the chart', () {
    expect(readoutCardCentre(390, 400), 320);
    expect(readoutCardCentre(-50, 400), 60);
    expect(readoutCardCentre(10, 80), 60);
  });
}
