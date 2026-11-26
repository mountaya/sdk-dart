part of 'mountaya_exception.dart';

/// Any 5xx: the request arrived and the API could not answer it.
///
/// [status] is the one it answered with, and a status outside 500 to 599 is refused with an
/// `ArgumentError`.
final class ServerException extends ApiException {
  /// A failure of [status] carrying what its answer said, each `null` where it said none.
  ServerException(
    int status, {
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(_serverStatus(status));

  @override
  String get name => 'ServerError';
}

int _serverStatus(int status) {
  if (status < 500 || status > 599) {
    throw ArgumentError.value(status, 'status', 'a server failure is a 5xx');
  }
  return status;
}
