import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/backoff_delay.dart';
import 'package:mountaya_client/src/retry/rules/is_retryable.dart';
import 'package:mountaya_client/src/retry/rules/parse_retry_after.dart';
import 'package:mountaya_tool/conformance.dart';

/// `transport.retry.eligibility`: whether an attempt is followed by another, its answer being one
/// the contract repeats and the wait that answer names fitting the call's budget.
///
/// An absent status is a network failure. The fixture's policy waits no time of its own, so the
/// only wait is the one `Retry-After` names, its draw taken at zero.
void main() {
  conformance('transport.retry.eligibility', (c) {
    final input = c.inputMap;
    final policy = RetryPolicy(
      maxRetries: (input['maxRetries'] as num).toInt(),
      baseDelay: Duration.zero,
      maxDelay: Duration.zero,
    );
    final attempt = (input['attempt'] as num).toInt();
    final repeated = isRetryable(
      attempt: attempt,
      status: (input['status'] as num?)?.toInt(),
      code: switch (input['code']) {
        final String code => ApiErrorCode(code),
        _ => null,
      },
      idempotent: input['idempotent'] == true,
      keyed: input['keyed'] == true,
      policy: policy,
    );
    final header = input['retryAfterHeader'] as String?;
    final retryAfter = header == null
        ? null
        : parseRetryAfter(header, DateTime.utc(1970));
    final fits =
        backoffDelay(
          attempt: attempt,
          draw: 0,
          policy: policy,
          waitBudget: policy.waitBudget,
          retryAfter: retryAfter,
        ) !=
        null;
    expectAgrees(repeated && fits, c.expect);
  });
}
