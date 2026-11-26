part of 'mountaya_exception.dart';

/// A 405: no such method on that path, whose `Allow` names the ones there are.
final class MethodNotAllowedException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  MethodNotAllowedException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(405);

  @override
  String get name => 'MethodNotAllowedError';
}
