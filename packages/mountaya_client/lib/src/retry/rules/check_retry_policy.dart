import '../../errors/contracts/mountaya_exception.dart';
import '../contracts/retry_policy.dart';

/// Refuses a policy with a negative count, wait or wait budget with `ConfigurationException`,
/// before any request carrying it leaves the process.
void checkRetryPolicy(RetryPolicy policy) {
  if (policy.maxRetries < 0) {
    throw ConfigurationException(
      'A retry policy repeats an attempt zero times or more, and this one says '
      '${policy.maxRetries}.',
    );
  }
  if (policy.baseDelay.isNegative) {
    throw ConfigurationException(
      "A retry policy's base delay is zero or more, and this one is "
      '${policy.baseDelay}.',
    );
  }
  if (policy.maxDelay.isNegative) {
    throw ConfigurationException(
      "A retry policy's ceiling is zero or more, and this one is "
      '${policy.maxDelay}.',
    );
  }
  if (policy.waitBudget.isNegative) {
    throw ConfigurationException(
      "A retry policy's wait budget is zero or more, and this one is "
      '${policy.waitBudget}.',
    );
  }
}
