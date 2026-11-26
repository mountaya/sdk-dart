import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/engines/measure_probe.dart';
import 'package:test/test.dart';

void main() {
  test('a probe records each line measured inside it, in order, and none '
      'measured outside it', () async {
    const first = [
      [0.0, 0.0],
      [0.01, 0.0],
    ];
    const second = [
      [1.0, 1.0],
    ];
    final probe = MeasureProbe();
    cumulativeMeters(first);
    await probe.inside(() async {
      cumulativeMeters(first);
      await Future<void>.delayed(Duration.zero);
      // Work the zone scheduled is recorded too.
      routeLengthMeters(second);
    });
    cumulativeMeters(second);
    expect(probe.lines, hasLength(2));
    expect(identical(probe.lines.first, first), isTrue);
    expect(identical(probe.lines.last, second), isTrue);
    expect(probe.toString(), 'MeasureProbe(lines: 2)');

    // Two probes record apart, the inner one's work its own.
    final outer = MeasureProbe();
    final inner = MeasureProbe();
    outer.inside(() {
      cumulativeMeters(first);
      inner.inside(() => cumulativeMeters(second));
    });
    expect(outer.lines, [first]);
    expect(inner.lines, [second]);
  });
}
