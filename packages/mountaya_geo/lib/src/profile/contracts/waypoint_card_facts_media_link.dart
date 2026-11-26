import 'package:meta/meta.dart';

/// One media link of a place's card (`geo.profile.waypoint-card`): its
/// author's label and address, as written, and the address a renderer anchors
/// it by, only where the address read past its white space is a web address;
/// any other is printed as its label.
///
/// Two are equal where every text is written alike, or absent on both.
@immutable
final class WaypointCardFactsMediaLink {
  /// The link [label] to [url], anchored by [href].
  const WaypointCardFactsMediaLink({
    required this.label,
    required this.url,
    this.href,
  });

  /// The link's label, as written.
  final String label;

  /// The link's address, as written, text to read rather than an address to
  /// anchor.
  final String url;

  /// The address a renderer anchors the link by, `null` where it is no web
  /// address.
  final String? href;

  @override
  bool operator ==(Object other) =>
      other is WaypointCardFactsMediaLink &&
      other.label == label &&
      other.url == url &&
      other.href == href;

  @override
  int get hashCode => Object.hash(label, url, href);

  @override
  String toString() => 'WaypointCardFactsMediaLink($label, $url, href: $href)';
}
