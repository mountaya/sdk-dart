import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.navigation.engine-walk`: a failure is identified where the engine
/// records it, so one failure and its copies are one, and two recorded apart
/// are two whatever their sources threw.
void main() {
  test(
    'a failure equals itself alone, two of the identical cause included',
    () {
      final cause = StateError('offline');
      final failure = RouteFailedNavigationError(
        cause,
        stackTrace: StackTrace.current,
      );
      final again = failure;

      expect(failure, again);
      expect(failure.hashCode, again.hashCode);
      expect(failure == RouteFailedNavigationError(cause), isFalse);
      expect(
        RouteFailedNavigationError(cause) == RouteFailedNavigationError(cause),
        isFalse,
      );
    },
  );

  test('every route of no vertex recorded is a failure of its own, and no '
      'route failure', () {
    final empty = EmptyRouteNavigationError();
    expect(empty, empty);
    expect(empty == EmptyRouteNavigationError(), isFalse);
    expect(empty == RouteFailedNavigationError(Object()), isFalse);
  });

  test('a state holding a failure equals one holding that failure alone', () {
    final failure = RouteFailedNavigationError(Exception('no signal'));
    expect(
      NavigationState(status: NavigationStatus.failed, error: failure),
      NavigationState(status: NavigationStatus.failed, error: failure),
    );
    expect(
      NavigationState(status: NavigationStatus.failed, error: failure) ==
          NavigationState(
            status: NavigationStatus.failed,
            error: RouteFailedNavigationError(failure.cause),
          ),
      isFalse,
    );
  });
}
