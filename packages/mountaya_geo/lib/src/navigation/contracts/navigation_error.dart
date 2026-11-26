import 'package:meta/meta.dart';

/// Why the last route request a navigation acted on failed: a Mountaya value,
/// never the failure of the engine underneath, which a consumer could only
/// match by importing what that engine keeps hidden.
///
/// A first route that fails leaves a navigation `failed` with one, and a new
/// route that fails leaves it `off-route` on the route it holds, with one. The
/// kinds below, [RouteFailedNavigationError] and [EmptyRouteNavigationError],
/// are every reason this build knows. The class is `abstract final` rather
/// than `sealed`, as the client's error ladder is, so a `switch` over it keeps
/// a default branch and a kind a later release adds reaches it rather than
/// breaking the build:
///
/// ```dart
/// final message = switch (state.error) {
///   RouteFailedNavigationError(:final cause) => 'No route: $cause',
///   EmptyRouteNavigationError() => 'The route holds no point',
///   _ => null,
/// };
/// ```
///
/// It is carried in a `NavigationState`, never thrown.
///
/// A failure is identified where the engine records it
/// (`geo.navigation.engine-walk`): each one built is its own, equal to itself
/// alone, so two failures recorded apart are two whatever their sources threw,
/// the same object included, and a state holding one never equals a state
/// holding another. No constructor is `const`, so no two failures are ever
/// made one object.
@immutable
abstract final class NavigationError {
  const NavigationError._();
}

/// A route request whose source failed: [cause] is what it threw, a client
/// exception for a request the API refused or a failure of the host's own.
///
/// It is equal to itself alone, as every [NavigationError] is: one recorded
/// for each request that fails, whatever the two sources threw.
final class RouteFailedNavigationError extends NavigationError {
  /// The failure of a route source that threw [cause], with the [stackTrace]
  /// it was thrown at where one is known: a failure of its own, unequal to
  /// every other.
  RouteFailedNavigationError(this.cause, {this.stackTrace}) : super._();

  /// What the route source threw.
  final Object cause;

  /// Where the route source threw [cause], or `null` where it is not known.
  final StackTrace? stackTrace;

  @override
  String toString() => 'NavigationError: the route request failed: $cause';
}

/// A route request whose source answered a route whose line holds no vertex,
/// which is no route to follow.
///
/// It is equal to itself alone, as every [NavigationError] is, so two routes
/// of no vertex recorded apart are two failures.
final class EmptyRouteNavigationError extends NavigationError {
  /// The failure of a route that holds no vertex: a failure of its own,
  /// unequal to every other.
  EmptyRouteNavigationError() : super._();

  @override
  String toString() => 'NavigationError: the route answered holds no vertex';
}
