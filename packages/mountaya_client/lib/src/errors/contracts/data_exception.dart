part of 'mountaya_exception.dart';

/// An error the API answered under a success: a Data API answer that carried GraphQL errors, or
/// that lacks its operation's field.
///
/// It is an [ApiException], so catching that catches it, and its [status] is the success it came
/// under, a 200, a status outside 200 to 299 being refused with an `ArgumentError`.
final class DataException extends ApiException {
  /// A failure answered under [status] carrying what its answer said, each `null` where it said
  /// none.
  DataException({
    int status = 200,
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(_successStatus(status));

  @override
  String get name => 'DataError';
}

int _successStatus(int status) {
  if (status < 200 || status > 299) {
    throw ArgumentError.value(
      status,
      'status',
      'a data failure comes under a success',
    );
  }
  return status;
}
