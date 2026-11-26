part of 'mountaya_exception.dart';

/// A 400: the request itself was refused, an `Idempotency-Key` sent again with another request
/// among it.
final class BadRequestException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  BadRequestException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(400);

  @override
  String get name => 'BadRequestError';
}
