part of 'mountaya_exception.dart';

/// A 413: a body over the operation's ceiling.
final class PayloadTooLargeException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  PayloadTooLargeException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(413);

  @override
  String get name => 'PayloadTooLargeError';
}
