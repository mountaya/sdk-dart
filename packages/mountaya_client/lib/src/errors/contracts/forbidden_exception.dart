part of 'mountaya_exception.dart';

/// A 403: missing scope, wrong organization, a calling page not allowed, or a member without the
/// role.
final class ForbiddenException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  ForbiddenException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(403);

  @override
  String get name => 'ForbiddenError';
}
