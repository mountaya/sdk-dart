import 'package:meta/meta.dart';

/// When a session token is next minted, counted from the moment its expiry was read, and whether a
/// timer is armed for it at all.
///
/// A delay that is not armed belongs to a token that arrived already spent, or to a clock far
/// enough out of step to make it look so, and the delay is kept only to say how far under the
/// floor it fell.
@immutable
final class RefreshDelay {
  /// A delay of [delay], armed where [isArmed].
  const RefreshDelay(this.delay, {required this.isArmed});

  /// How long until the token is minted again; negative for a token already past its expiry.
  final Duration delay;

  /// Whether a timer is armed for [delay].
  final bool isArmed;

  @override
  bool operator ==(Object other) =>
      other is RefreshDelay && other.delay == delay && other.isArmed == isArmed;

  @override
  int get hashCode => Object.hash(delay, isArmed);

  @override
  String toString() => 'RefreshDelay($delay, isArmed: $isArmed)';
}
