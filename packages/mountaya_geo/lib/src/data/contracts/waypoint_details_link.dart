import 'package:meta/meta.dart';

/// One link of a place: its [label], and where it leads
/// (`geo.data.itinerary-waypoints`).
///
/// Two are equal where both texts are written alike.
@immutable
final class WaypointDetailsLink {
  /// The link [label] leading to [url].
  const WaypointDetailsLink({required this.label, required this.url});

  /// The words the link is shown with.
  final String label;

  /// Where the link leads, the address the wire answered as it wrote it
  /// (`WaypointDetailsContact`).
  final String url;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsLink && other.label == label && other.url == url;

  @override
  int get hashCode => Object.hash(label, url);

  @override
  String toString() => 'WaypointDetailsLink($label, $url)';
}
