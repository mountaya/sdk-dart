import 'package:meta/meta.dart';

/// One photo of a place, at its [url], with its [caption] where it states one
/// (`geo.data.itinerary-waypoints`).
///
/// Two are equal where both texts are written alike.
@immutable
final class WaypointDetailsPhoto {
  /// The photo at [url].
  const WaypointDetailsPhoto({required this.url, this.caption});

  /// Where the photo is, the address the wire answered as it wrote it
  /// (`WaypointDetailsContact`).
  final String url;

  /// The photo's caption, `null` where it states none.
  final String? caption;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsPhoto &&
      other.url == url &&
      other.caption == caption;

  @override
  int get hashCode => Object.hash(url, caption);

  @override
  String toString() => 'WaypointDetailsPhoto(url: $url, caption: $caption)';
}
