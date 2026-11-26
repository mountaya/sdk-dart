part of 'mountaya_exception.dart';

/// A 401: no valid credential, or none where one is required.
final class AuthenticationException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  AuthenticationException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(401);

  @override
  String get name => 'AuthenticationError';
}
