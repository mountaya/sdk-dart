part of 'map_event.dart';

/// One of the map's own requests refused access, a 401, a 402 or a 403, with
/// the status and the address refused, the empty text where the renderer
/// reported none (`map.events.access-refused`).
///
/// It is never told as a [MapEventFailure] too.
final class MapEventAccessRefused extends MapEvent {
  /// The refusal [status] of [url].
  const MapEventAccessRefused({required this.status, required this.url})
    : super._();

  /// The status the refusal carried.
  final int status;

  /// The address refused, or the empty text where none was reported.
  final String url;

  @override
  bool operator ==(Object other) =>
      other is MapEventAccessRefused &&
      other.status == status &&
      other.url == url;

  @override
  int get hashCode => Object.hash(status, url);

  @override
  String toString() => 'AccessRefused($status, $url)';
}
