part of 'mountaya_exception.dart';

/// A 409 coded `IDEMPOTENCY_KEY_IN_USE`: a request carrying the same `Idempotency-Key` is still
/// running, so the write may still be made.
///
/// The client asks again with the same key until its wait budget is spent, and raises this once it
/// stops asking, carrying the key the caller sends the same call again with, never a new one.
final class IdempotencyKeyInUseException extends ConflictException {
  /// A failure carrying what its answer said, each `null` where it said none.
  IdempotencyKeyInUseException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  });

  @override
  String get name => 'IdempotencyKeyInUseError';
}
