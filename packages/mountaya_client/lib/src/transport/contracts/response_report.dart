import 'package:meta/meta.dart';

import '../../ratelimit/contracts/rate_limit_state.dart';
import 'operation_declaration.dart';

/// What a client's `onResponse` hook is told of one attempt an answer came back to
/// (SPEC.md section 4).
///
/// An attempt that never arrived has no answer to report. The hook is told of every other one, a
/// failure, an attempt that is repeated and every open of an event stream included, and nothing it
/// does changes what the call answers.
@immutable
final class ResponseReport {
  /// A report of one attempt.
  const ResponseReport({
    required this.operationId,
    required this.surface,
    required this.status,
    required this.attempt,
    this.isReplayed = false,
    this.requestId,
    this.rateLimit,
  });

  /// The contract's name for the operation the attempt called.
  final String operationId;

  /// The surface the operation belongs to.
  final Surface surface;

  /// The status the answer arrived with.
  final int status;

  /// Which attempt of the call the answer came back to, 0 for the first, a dropped one counted.
  final int attempt;

  /// Whether the answer is one the API kept for a key it had seen and gave again, which
  /// `Idempotent-Replayed: true` says.
  final bool isReplayed;

  /// The answer's `X-Request-Id` exactly as sent, or `null` where it sent none.
  final String? requestId;

  /// The state the answer's rate-limit headers describe, or `null` where they describe none.
  final RateLimitState? rateLimit;

  @override
  bool operator ==(Object other) =>
      other is ResponseReport &&
      other.operationId == operationId &&
      other.surface == surface &&
      other.status == status &&
      other.attempt == attempt &&
      other.isReplayed == isReplayed &&
      other.requestId == requestId &&
      other.rateLimit == rateLimit;

  @override
  int get hashCode => Object.hash(
    operationId,
    surface,
    status,
    attempt,
    isReplayed,
    requestId,
    rateLimit,
  );

  @override
  String toString() =>
      'ResponseReport(${surface.name} $operationId, status: $status, attempt: $attempt, '
      'isReplayed: $isReplayed, requestId: $requestId, rateLimit: $rateLimit)';
}
