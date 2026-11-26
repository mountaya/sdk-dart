import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';
import 'package:test/test.dart';

/// How many comparisons a [_Probe] was asked since the test began.
int _comparisons = 0;

/// An element that counts each comparison it is asked, standing for the work a comparison does
/// on what a value holds.
final class _Probe {
  @override
  bool operator ==(Object other) {
    _comparisons += 1;
    return other is _Probe;
  }

  @override
  int get hashCode => 0;
}

void main() {
  setUp(() => _comparisons = 0);

  test('a value compared with itself reads nothing it holds', () {
    final positions = [for (var index = 0; index < 10000; index += 1) _Probe()];
    final properties = {
      for (var index = 0; index < 10000; index += 1) 'p$index': _Probe(),
    };

    expect(geoEquals(positions, positions), isTrue);
    expect(geoEquals(properties, properties), isTrue);
    expect(geoEquals([positions], [positions]), isTrue);
    expect(_comparisons, 0);

    expect(geoEquals(positions, List.of(positions)), isTrue);
    expect(_comparisons, 0, reason: 'each item of a copy is itself');

    final equal = [for (var index = 0; index < 10000; index += 1) _Probe()];
    expect(geoEquals(positions, equal), isTrue);
    expect(
      _comparisons,
      10000,
      reason: 'an equal value is compared item by item',
    );
  });

  test('an identical NaN reads equal, and 0 and -0 stay apart', () {
    const nan = double.nan;
    final line = [
      [nan, 0.0],
    ];

    expect(geoEquals(nan, nan), isTrue);
    expect(geoEquals(line, line), isTrue);
    expect(
      geoEquals(line, [
        [nan, 0.0],
      ]),
      isTrue,
    );
    expect(geoEquals(0.0, -0.0), isFalse);
    expect(geoEquals(-0.0, -0.0), isTrue);
    expect(geoEquals([0.0], [-0.0]), isFalse);
  });
}
