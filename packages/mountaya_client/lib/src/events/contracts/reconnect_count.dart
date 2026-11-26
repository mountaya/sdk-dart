import 'package:meta/meta.dart';

/// What a reader counts of its opens since the last that made progress, or since the last
/// `reconnect` (`transport.events.reconnect`).
@immutable
final class ReconnectCount {
  /// A count of [opens] without progress, [unavailableOpens] of them answered 503, the first of
  /// those at [firstUnavailable].
  const ReconnectCount({
    this.opens = 0,
    this.unavailableOpens = 0,
    this.firstUnavailable,
  });

  /// Every open without progress, which the ceiling of the next wait doubles with.
  final int opens;

  /// The opens among them answered 503 on a stream whose rules hold such opens
  /// to time.
  final int unavailableOpens;

  /// When the first of those was answered, on the client's clock.
  final DateTime? firstUnavailable;

  @override
  bool operator ==(Object other) =>
      other is ReconnectCount &&
      other.opens == opens &&
      other.unavailableOpens == unavailableOpens &&
      other.firstUnavailable == firstUnavailable;

  @override
  int get hashCode => Object.hash(opens, unavailableOpens, firstUnavailable);
}
