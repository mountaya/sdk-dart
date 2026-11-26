import '../../generated/api_error_code.dart';
import '../../ratelimit/contracts/rate_limit_state.dart';
import 'monthly_allowance_step.dart';

/// What a 402 tells a caller: where each of its remedies is taken, with the API's message naming
/// which one applies.
const String billingStep =
    "The API's message says which applies: a product of the organization's agreement is changed "
    'with Mountaya (https://mountaya.com/en/contact/), and a missing payment method is added, or an '
    "invoice still owed paid, in the organization's billing settings.";

/// What a 429 coded `LIMIT_REACHED` asks a caller to do: no wait lifts a ceiling.
const String ceilingStep =
    'No wait lifts a ceiling, so this call is not repeated: free a place in what the error\'s '
    "metadata names, or change the organization's agreement with Mountaya "
    '(https://mountaya.com/en/contact/) where it sets that ceiling.';

/// What a 401 asks a caller to check, whatever the call.
const String credentialStep =
    'Check the credential this client sends: a key that is unknown, rotated or disabled, and a '
    'session token that has expired, are refused.';

/// What a 401 adds for a call that acts as a member.
const String memberSessionStep =
    "This call acts as the user its session token was minted for, so mint the token with "
    "postSession's user_id set to that user.";

/// What a 401 on `postSession` asks a caller to check: the secret key, which it alone takes.
const String secretKeyStep =
    'Check the secret key this client sends: one that is unknown, revoked or malformed, or one of a '
    'canceled organization, is refused.';

/// What a 403 asks a caller to check, whatever the call.
const String forbiddenStep =
    'Check that the key carries the scope this call needs, that the resource belongs to the key\'s '
    'organization, and that the page calling is one the organization allows.';

/// What a 403 adds for a call that acts as a member.
const String actingUserStep =
    "This call acts as the user its session token names (postSession's user_id), who must be a "
    "member of the key's organization holding the role the call asks.";

/// What a 403 on `postSession` asks a caller to check.
const String mintRefusalStep =
    "Check that the publishable key in the body is one this secret key's organization issued, and "
    'that user_id names a member of that organization or a user holding an invitation to it.';

/// What a 412 asks a caller to do: the tag the write named is stale.
const String preconditionStep =
    'The resource changed since the etag this write names was read: read it again, and decide what '
    'the write should be now.';

/// What the 409 coded `IDEMPOTENCY_ANSWER_UNAVAILABLE` asks a caller to do.
const String idempotentAnswerStep =
    'The write was made, and its answer cannot be given again: read the resource again rather than '
    'sending the write once more.';

/// What the 409 coded `IDEMPOTENCY_KEY_IN_USE` asks a caller to do once the client stopped asking.
const String keyInUseStep =
    "The first request with this Idempotency-Key is still running: send the same call again with "
    "the error's idempotencyKey, never a new key, which would make the write twice.";

/// What a 429 on `postSession` adds.
const String mintLimitStep =
    'Minting is limited per secret key, per client IP address and secret key whose requests '
    'keep failing, and per user_id it refuses, so check the publishable key and the user_id '
    'before asking again.';

/// Returns what a caller can do about a failure of [status], its first entry coded [code], or
/// `null` where the status names nothing to do (SPEC.md section 4).
///
/// Each text is the one `sdk-typescript` writes, word for word, as `sdk-swift` and `sdk-kotlin`
/// copy it. [actsAsMember] and [requiresSecretKey] are what the failed call's operation declares,
/// which sharpen the step; [retryAfter] is the wait the answer named, counted from [answeredAt],
/// and [rateLimit] the state it described.
String? nextStep({
  required int status,
  required ApiErrorCode? code,
  required Duration? retryAfter,
  required RateLimitState? rateLimit,
  required bool actsAsMember,
  required bool requiresSecretKey,
  required DateTime? answeredAt,
}) {
  switch (status) {
    case 401:
      if (requiresSecretKey) return secretKeyStep;
      if (actsAsMember) return '$credentialStep $memberSessionStep';
      return credentialStep;
    case 402:
      return billingStep;
    case 403:
      if (requiresSecretKey) return mintRefusalStep;
      if (actsAsMember) return '$forbiddenStep $actingUserStep';
      return forbiddenStep;
    case 409:
      return switch (code) {
        ApiErrorCode.idempotencyAnswerUnavailable => idempotentAnswerStep,
        ApiErrorCode.idempotencyKeyInUse => keyInUseStep,
        _ => null,
      };
    case 412:
      return preconditionStep;
    case 429:
      if (code == ApiErrorCode.limitReached) return ceilingStep;
      if (isMonthlyAllowanceSpent(rateLimit)) {
        return monthlyAllowanceStep(retryAfter, answeredAt);
      }
      final wait = waitStep(retryAfter);
      return requiresSecretKey ? '$wait $mintLimitStep' : wait;
    default:
      return null;
  }
}

/// Returns what a 429 asks a caller to do where a wait lifts it: wait the whole seconds the answer
/// named, or, where it named none, wait without a number.
String waitStep(Duration? retryAfter) {
  final seconds = retryAfter?.inSeconds ?? 0;
  return seconds <= 0
      ? 'Wait before calling again.'
      : 'Wait ${countOfSeconds(seconds)} before calling again.';
}

/// Returns a whole count of seconds, in the singular for one: `1 second`, `23 seconds`.
String countOfSeconds(int count) =>
    '$count ${count == 1 ? 'second' : 'seconds'}';
