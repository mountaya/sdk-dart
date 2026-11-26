import 'package:mountaya_client/mountaya_client.dart';

import 'navigation_route.dart';

/// How a navigation asks for a route, and the seam that keeps the geo layer
/// from calling the network: the host's own call, the Data API's `directions`
/// through its client or a saved itinerary's segment, answering the
/// [NavigationRoute] to follow for [request].
///
/// A route is read from the surface that wrote it: its steps through
/// `readDirectionsSteps` for the Data API and `readItineraryDirectionsSteps`
/// for a REST directions segment. What its future fails with, or what it
/// throws, is the failure the navigation records, in a
/// `RouteFailedNavigationError`.
///
/// [signal] aborts where the navigation abandons the request, by a stop or a
/// close, so a source that hands it to its call, through `RequestOptions`, ends
/// that call then; its answer is dropped whatever it is.
///
/// ```dart
/// final NavigationRouteSource<DirectionsInput> source =
///     (input, signal) async {
///       final result = await mountaya.data.directions(
///         input: input,
///         options: RequestOptions(signal: signal),
///       );
///       return yourRouteOf(result);
///     };
/// ```
///
/// [Request] is what the host asks a route for, a destination, waypoints or a
/// segment's id, handed to the source as the host made it.
typedef NavigationRouteSource<Request> =
    Future<NavigationRoute> Function(Request request, AbortSignal signal);
