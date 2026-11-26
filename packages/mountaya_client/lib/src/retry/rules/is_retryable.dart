import '../../generated/api_error_code.dart';
import '../contracts/retry_policy.dart';

/// Returns whether a failed attempt is followed by another, before the wait its answer names is
/// held to the call's budget (`transport.retry.eligibility`).
///
/// [attempt] counts the attempts already repeated, so the first attempt is 0. [status] is the
/// answer's status, `null` where no answer arrived, and [code] its first entry's code. [idempotent]
/// is what the operation declares, its `x-idempotent` on REST and `true` for every Data API
/// operation, and [keyed] says the request carried an `Idempotency-Key`.
///
/// A 409 is decided first and alone: one coded `IDEMPOTENCY_KEY_IN_USE` is repeated where the
/// request carried a key, counted against no ceiling of attempts; any other is not. A 429 coded
/// `LIMIT_REACHED` refuses a ceiling and is never repeated. Past the policy's `maxRetries` nothing
/// else is. Any other 429 always is, since the API did nothing. A 502, 503 or 504, and an answer
/// that never came, are repeated where the operation declares itself idempotent or the request
/// carried a key. Every other status, a 412 among them, is a statement about the request itself.
bool isRetryable({
  required int attempt,
  required int? status,
  required ApiErrorCode? code,
  required bool idempotent,
  required bool keyed,
  required RetryPolicy policy,
}) {
  if (status == 409) return keyed && code == ApiErrorCode.idempotencyKeyInUse;
  if (status == 429 && code == ApiErrorCode.limitReached) return false;
  if (attempt >= policy.maxRetries) return false;
  return switch (status) {
    429 => true,
    null || 502 || 503 || 504 => idempotent || keyed,
    _ => false,
  };
}
