import '../../ratelimit/contracts/rate_limit_state.dart';
import 'next_step.dart';

/// The policy the monthly allowance is counted under, as `RateLimit-Policy` names it.
const String monthlyAllowancePolicy = 'month';

/// The latest instant a step names, the last second of the year 9999: a wait that ends past it is
/// named in seconds alone.
final DateTime _latestInstant = DateTime.utc(9999, 12, 31, 23, 59, 59);

/// Returns whether a 429's rate-limit [state] says it was refused for a spent monthly allowance:
/// its `month` policy has nothing left, and no other policy it lists is spent.
bool isMonthlyAllowanceSpent(RateLimitState? state) {
  final policies = state?.policies ?? const [];
  return policies.any(
        (policy) =>
            policy.name == monthlyAllowancePolicy && policy.remaining == 0,
      ) &&
      policies.every(
        (policy) =>
            policy.name == monthlyAllowancePolicy || policy.remaining != 0,
      );
}

/// Returns the sentence that names when the allowance renews: in the whole seconds [retryAfter]
/// names, counted from [answeredAt], and the instant in UTC they end, each left out where it is not
/// known.
String monthlyAllowanceStep(Duration? retryAfter, DateTime? answeredAt) {
  final seconds = retryAfter?.inSeconds ?? 0;
  var time = '';
  if (seconds > 0) {
    final end = answeredAt?.toUtc().add(Duration(seconds: seconds));
    final written = end != null && !end.isAfter(_latestInstant)
        ? ' (at ${_toTheSecond(end)})'
        : '';
    time = ' in ${countOfSeconds(seconds)}$written';
  }
  return "The organization's monthly allowance on this API is spent: it renews when the next "
      'billing period begins$time, so this call is not repeated before then. A larger allowance '
      "is set in the organization's agreement with Mountaya (https://mountaya.com/en/contact/).";
}

/// [instant] in UTC to the second, `2026-12-01T00:00:00Z`, its fraction dropped.
String _toTheSecond(DateTime instant) {
  final utc = instant.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}'
      'T${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)}Z';
}
