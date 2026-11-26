import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

NavigationProgress _progress(double along, {double? duration}) =>
    NavigationProgress(
      along: along,
      step: 0,
      next: 1,
      toManeuver: NavigationRemainder(distance: along, duration: duration),
      toArrival: NavigationRemainder(distance: along, duration: duration),
    );

/// A Geo value compares as the contract compares a route: structurally, `NaN`
/// the same as `NaN`, and 0 another than -0.
void main() {
  test('a reading at no number is the same as another, and hashes alike', () {
    final a = NavigationState(
      status: NavigationStatus.navigating,
      progress: _progress(double.nan),
    );
    final b = NavigationState(
      status: NavigationStatus.navigating,
      progress: _progress(double.nan),
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('a reading at -0 is another than one at 0', () {
    expect(_progress(0) == _progress(-0.0), isFalse);
    expect(
      const NavigationRemainder(distance: 0, duration: 0) ==
          const NavigationRemainder(distance: 0, duration: -0.0),
      isFalse,
    );
  });

  test('a remainder stating no duration is another than one stating 0', () {
    expect(
      const NavigationRemainder(distance: 1, duration: null) ==
          const NavigationRemainder(distance: 1, duration: 0),
      isFalse,
    );
  });

  test('the idle state holds nothing', () {
    expect(NavigationState.idle.status, NavigationStatus.idle);
    expect(NavigationState.idle.route, isNull);
    expect(NavigationState.idle.progress, isNull);
    expect(NavigationState.idle.error, isNull);
  });

  test('two routes compare by their vertices, a fresh copy the same', () {
    const a = NavigationRoute(
      line: [
        [6.86, 45.92],
        [6.87, double.nan],
      ],
    );
    const b = NavigationRoute(
      line: [
        [6.86, 45.92],
        [6.87, double.nan],
      ],
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a ==
          const NavigationRoute(
            line: [
              [6.86, 45.92],
              [6.87, double.nan],
            ],
            duration: 0,
          ),
      isFalse,
    );
  });
}
