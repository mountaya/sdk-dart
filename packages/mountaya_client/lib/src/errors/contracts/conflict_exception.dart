part of 'mountaya_exception.dart';

/// A 409: a concurrent edit, a duplicate, or a state that forbids the act.
///
/// It is the one row with rows beneath it, the two 409s that answer an `Idempotency-Key`,
/// [IdempotencyKeyInUseException] and [IdempotentAnswerUnavailableException], so a caller that
/// catches a conflict catches both.
final class ConflictException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  ConflictException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(409);

  @override
  String get name => 'ConflictError';
}
