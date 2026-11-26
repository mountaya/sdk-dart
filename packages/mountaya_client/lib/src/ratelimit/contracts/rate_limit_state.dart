import 'package:meta/meta.dart';

import 'rate_limit_policy.dart';

/// The limits an answer says it was counted against, as its `RateLimit-Policy` and `RateLimit`
/// fields describe them (`transport.ratelimit.parse`).
///
/// It is reported, never counted against: the client delays no request on what it says, since an
/// organization's figures are its agreement's and the API is what holds them.
@immutable
final class RateLimitState {
  /// A state of [policies].
  const RateLimitState(this.policies);

  /// One policy per String member of `RateLimit-Policy`, in the order the field lists them.
  final List<RateLimitPolicy> policies;

  @override
  bool operator ==(Object other) {
    if (other is! RateLimitState) return false;
    if (other.policies.length != policies.length) return false;
    for (var i = 0; i < policies.length; i++) {
      if (other.policies[i] != policies[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(policies);

  @override
  String toString() => 'RateLimitState($policies)';
}
