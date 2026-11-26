import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a name is centred under its place', () {
    expect(
      axisLabelBox('a#0', x: 200, textWidth: 40, width: 400),
      const AxisLabelBox(key: 'a#0', left: 180, right: 220),
    );
  });

  test('a name near an edge moves inside the row', () {
    expect(
      axisLabelBox('a#0', x: 5, textWidth: 40, width: 400),
      const AxisLabelBox(key: 'a#0', left: 0, right: 40),
    );
    expect(
      axisLabelBox('a#0', x: 398, textWidth: 40, width: 400),
      const AxisLabelBox(key: 'a#0', left: 360, right: 400),
    );
  });
}
