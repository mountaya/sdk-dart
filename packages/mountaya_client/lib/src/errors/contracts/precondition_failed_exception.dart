part of 'mountaya_exception.dart';

/// A 412: the `If-Match` a conditional write sent names a tag the resource no longer carries, and
/// [etag] is the resource's tag now.
///
/// It is never repeated: the caller reads the resource again and decides what the write should be.
final class PreconditionFailedException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  PreconditionFailedException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(412);

  @override
  String get name => 'PreconditionFailedError';
}
