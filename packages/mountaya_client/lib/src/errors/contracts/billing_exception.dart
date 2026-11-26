part of 'mountaya_exception.dart';

/// A 402, whatever its entries carry: not entitled to what the call needs, billed by card with no
/// payment method on file, or a subscription opened while invoices are still owed.
///
/// Each is resolved by changing the arrangement or its billing details, never in code. A ceiling is
/// never one: it is a [RateLimitException].
final class BillingException extends ApiException {
  /// A failure carrying what its answer said, each `null` where it said none.
  BillingException({
    super.errors,
    super.metadata,
    super.retryAfter,
    super.requestId,
    super.rateLimit,
    super.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super(402);

  @override
  String get name => 'BillingError';
}
