import 'package:meta/meta.dart';

import 'followed_route.dart';
import 'navigation_error.dart';
import 'navigation_progress.dart';
import 'navigation_status.dart';

/// What a navigation reports: the status it is in, the route it follows,
/// where the traveller stands on it, and why the last route request it acted
/// on failed.
///
/// A renderer draws it and decides none of it, so a Mountaya map and a host's
/// own screen show one navigation. Two are equal where every member is, a
/// route and a reading by what they hold, so an engine reports a state only
/// where it differs from the one it holds.
@immutable
final class NavigationState {
  /// A navigation in [status], following [route], with the traveller's
  /// [progress] on it and the [error] of the last request acted on.
  const NavigationState({
    required this.status,
    this.route,
    this.progress,
    this.error,
  });

  /// `idle`, holding no route, no reading and no error: where a navigation
  /// starts, and where a stop leaves it.
  static const NavigationState idle = NavigationState(
    status: NavigationStatus.idle,
  );

  /// The status the navigation is in.
  final NavigationStatus status;

  /// The route followed, or `null` where the navigation holds none.
  final FollowedRoute? route;

  /// Where the traveller stands on [route], from the last position read on
  /// it, or `null` before any.
  final NavigationProgress? progress;

  /// Why the last route request the navigation acted on failed, or `null`
  /// where none did since the last start or the last route that landed.
  final NavigationError? error;

  @override
  bool operator ==(Object other) =>
      other is NavigationState &&
      other.status == status &&
      other.route == route &&
      other.progress == progress &&
      other.error == error;

  @override
  int get hashCode => Object.hash(status, route, progress, error);

  @override
  String toString() =>
      'NavigationState(${status.id}, route: $route, progress: $progress, '
      'error: $error)';
}
