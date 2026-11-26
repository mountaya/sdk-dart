import 'package:meta/meta.dart';

import '../../abort/contracts/abort_signal.dart';
import '../../retry/contracts/retry_policy.dart';

/// What one call sets for itself, apart from what it sends (SPEC.md section 4): its retry policy,
/// the wait budget among it, the budget each of its attempts has, and its [AbortSignal].
///
/// Every printed method ends with `options:`, so a setting added here reaches every call at once
/// and changes no call site.
@immutable
final class RequestOptions {
  /// Options naming what this call sets; anything left `null` is the client's.
  const RequestOptions({this.retry, this.timeout, this.signal});

  /// The call's own retry policy, its wait budget among it, or `null` where the call follows its
  /// client's.
  final RetryPolicy? retry;

  /// The call's own budget for each of its attempts, or `null` where the call takes the larger of
  /// its client's and the operation's own plus five seconds.
  ///
  /// A budget the call names is the attempt's, shorter or longer than the API's, and one of zero
  /// or less is refused with `ConfigurationException` before any request.
  final Duration? timeout;

  /// The signal that withdraws the call, or `null` where nothing does.
  final AbortSignal? signal;

  @override
  bool operator ==(Object other) =>
      other is RequestOptions &&
      other.retry == retry &&
      other.timeout == timeout &&
      identical(other.signal, signal);

  @override
  int get hashCode => Object.hash(retry, timeout, identityHashCode(signal));

  @override
  String toString() =>
      'RequestOptions(retry: $retry, timeout: $timeout, '
      'signal: ${signal == null ? 'none' : 'given'})';
}
