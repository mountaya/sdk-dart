part of 'mountaya_exception.dart';

/// A 404: no such resource, or none this credential can view.
final class NotFoundException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  NotFoundException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(404);

  @override
  String get name => 'NotFoundError';
}
