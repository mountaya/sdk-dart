part of 'mountaya_exception.dart';

/// A 409 coded `IDEMPOTENCY_ANSWER_UNAVAILABLE`: the request that first carried the
/// `Idempotency-Key` made its write, and its answer cannot be given again.
///
/// It is never repeated, and [answer] is what the API names of the answer the write was first
/// given.
final class IdempotentAnswerUnavailableException extends ConflictException {
  /// A failure carrying what its answer said, each `null` where it said none.
  IdempotentAnswerUnavailableException({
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
  String get name => 'IdempotentAnswerUnavailableError';

  /// The answer the write was first given, as `extensions.metadata` states it: its status where the
  /// metadata states a whole number there, and its `Location` and `ETag` where it states a string,
  /// each `null` otherwise.
  ///
  /// The write was made, and this is what its caller reads the resource again from.
  IdempotentAnswer get answer => IdempotentAnswer.of(metadata);
}
