part of 'mountaya_exception.dart';

/// A 429: a limit counted over a window is spent until the window resets, and [retryAfter] is the
/// wait the answer names; or a ceiling is reached, the seats, the published itineraries or zones an
/// arrangement allows, the invitations an organization may have waiting at once or the itineraries
/// a personal space keeps.
///
/// A ceiling's [code] reads `LIMIT_REACHED`, and its [metadata] names the ceiling with what it
/// allows and what is held. No wait lifts a ceiling, so the API names none, [retryAfter] is `null`,
/// and the client never repeats it. A caller tells a ceiling from a spent window by its code, never
/// by the wait it lacks.
final class RateLimitException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  RateLimitException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(429);

  @override
  String get name => 'RateLimitError';
}
