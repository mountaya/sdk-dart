import 'package:meta/meta.dart';

/// One labelled fact a place's card states (`geo.profile.waypoint-card`): the
/// reader's noun and the value beside it, the address a reader acts on it
/// through where it has one, a phone's `tel:` and an email's `mailto:` among
/// them, and whether that address leaves the app.
///
/// Two are equal where every member is.
@immutable
final class WaypointCardFactsLine {
  /// The fact [value], labelled [label], acted on through [href].
  const WaypointCardFactsLine({
    required this.label,
    required this.value,
    this.href,
    this.isExternal = false,
  });

  /// The reader's noun for the fact, a word of the scope's `waypointCard`
  /// section.
  final String label;

  /// The fact, as written.
  final String value;

  /// The address a reader acts on the fact through, `null` where it is none.
  final String? href;

  /// Whether [href] leaves the app, a website or a booking page.
  final bool isExternal;

  @override
  bool operator ==(Object other) =>
      other is WaypointCardFactsLine &&
      other.label == label &&
      other.value == value &&
      other.href == href &&
      other.isExternal == isExternal;

  @override
  int get hashCode => Object.hash(label, value, href, isExternal);

  @override
  String toString() =>
      'WaypointCardFactsLine($label, $value, href: $href, '
      'isExternal: $isExternal)';
}
