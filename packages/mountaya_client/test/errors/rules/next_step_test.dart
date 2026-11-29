import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/errors/rules/next_step.dart';
import 'package:test/test.dart';

/// An error's message ends on the first SDK's step for its failure, word for word, chosen by the
/// status, the code and what the operation declares of its credentials, as `CONTRACT-GAPS.md`
/// answers `sdk/SPEC.md` section 3's silence on it.
void main() {
  String? step(
    int status, {
    ApiErrorCode? code,
    Duration? retryAfter,
    RateLimitState? rateLimit,
    bool actsAsMember = false,
    bool requiresSecretKey = false,
    DateTime? answeredAt,
  }) => nextStep(
    status: status,
    code: code,
    retryAfter: retryAfter,
    rateLimit: rateLimit,
    actsAsMember: actsAsMember,
    requiresSecretKey: requiresSecretKey,
    answeredAt: answeredAt,
  );

  test('is sharpened by what the operation declares of its credentials', () {
    expect(step(401), credentialStep);
    expect(step(401, actsAsMember: true), '$credentialStep $memberSessionStep');
    expect(step(401, requiresSecretKey: true), secretKeyStep);
    expect(step(403), forbiddenStep);
    expect(step(403, actsAsMember: true), '$forbiddenStep $actingUserStep');
    expect(step(403, requiresSecretKey: true), mintRefusalStep);
    expect(
      step(
        429,
        retryAfter: const Duration(seconds: 1),
        requiresSecretKey: true,
      ),
      'Wait 1 second before calling again. $mintLimitStep',
    );
  });

  test('is chosen by the code where the status alone does not say', () {
    expect(step(402), billingStep);
    expect(
      step(409, code: ApiErrorCode.idempotencyAnswerUnavailable),
      idempotentAnswerStep,
    );
    expect(step(409, code: ApiErrorCode.idempotencyKeyInUse), keyInUseStep);
    expect(step(409, code: ApiErrorCode.conflict), isNull);
    expect(step(429, code: ApiErrorCode.limitReached), ceilingStep);
    expect(step(429), 'Wait before calling again.');
    expect(step(404), isNull);
  });

  test('names the instant a spent monthly allowance renews, in UTC', () {
    expect(
      step(
        429,
        retryAfter: const Duration(seconds: 3600),
        rateLimit: const RateLimitState([
          RateLimitPolicy(name: 'month', quota: 100, remaining: 0),
        ]),
        answeredAt: DateTime.utc(2026, 11, 30, 23, 0, 0, 400),
      ),
      contains('begins in 3600 seconds (at 2026-12-01T00:00:00Z), so'),
    );
  });
}
