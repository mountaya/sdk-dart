part of 'map_event.dart';

/// One of the map's own requests failing for any reason but a refusal of
/// access, with the address it was made to and the status it carried, or
/// `null` where none answered, and what failed where the map knows it: a
/// request whose credential could not be read carries what the read threw.
final class MapEventFailure extends MapEvent {
  /// The failure of [url], carrying [status] where an answer carried one,
  /// and [cause] where the map knows what failed.
  const MapEventFailure({required this.url, required this.status, this.cause})
    : super._();

  /// The address the request was made to, or the empty text where none was
  /// reported.
  final String url;

  /// The status the answer carried, or `null` where none answered.
  final int? status;

  /// What failed, where the map knows it: what a read of the client's
  /// credential threw, for a request that never left for want of one
  /// (`map.events.access-refused`); `null` otherwise.
  final Object? cause;

  @override
  bool operator ==(Object other) =>
      other is MapEventFailure &&
      other.url == url &&
      other.status == status &&
      other.cause == cause;

  @override
  int get hashCode => Object.hash(url, status, cause);

  @override
  String toString() => cause == null
      ? 'RequestFailed($url, $status)'
      : 'RequestFailed($url, $status, cause: $cause)';
}
