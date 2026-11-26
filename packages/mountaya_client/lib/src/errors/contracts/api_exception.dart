part of 'mountaya_exception.dart';

/// An error the API answered: an answer that arrived with a failing status, or a Data API answer
/// that carried errors under a success, with the envelope it carried and what its headers said.
///
/// Each 4xx a caller acts on has a subclass of its own, the whole 5xx range shares
/// [ServerException], a 402 is one [BillingException] and a 429 one [RateLimitException] whatever
/// their entries carry, and the two 409s that answer an `Idempotency-Key` are subclasses of
/// [ConflictException]. A status with no class of its own is an `ApiException` itself, and
/// [ApiException.of] builds the class a status falls on.
final class ApiException extends MountayaException {
  /// A failure of [status] carrying what its answer said, each `null` where it said none, with
  /// [cause] riding along.
  ApiException(
    this.status, {
    this.errors = const [],
    this.metadata,
    this.retryAfter,
    this.requestId,
    this.rateLimit,
    this.etag,
    super.idempotencyKey,
    super.cause,
    super.causeStackTrace,
  }) : super._('');

  /// Returns the failure an answer of [status] carrying [errors] is: the class of its row of the
  /// contract's error ladder, or an `ApiException` itself where the status has none.
  ///
  /// A success raised as an error is a [DataException], since only the Data API answers a failure
  /// under one. A 402 and a 429 are one class whatever their code, and only a 409 reads the
  /// classifying code, the first entry's, exactly as the contract spells it.
  factory ApiException.of(
    int status, {
    List<ErrorEntry> errors = const [],
    Object? metadata,
    Duration? retryAfter,
    String? requestId,
    RateLimitState? rateLimit,
    String? etag,
    String? idempotencyKey,
    Object? cause,
    StackTrace? causeStackTrace,
  }) {
    final code = errors.isEmpty ? null : errors.first.code;
    return switch (status) {
      >= 200 && < 300 => DataException(
        status: status,
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      400 => BadRequestException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      401 => AuthenticationException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      402 => BillingException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      403 => ForbiddenException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      404 => NotFoundException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      405 => MethodNotAllowedException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      409 when code == ApiErrorCode.idempotencyKeyInUse =>
        IdempotencyKeyInUseException(
          errors: errors,
          metadata: metadata,
          retryAfter: retryAfter,
          requestId: requestId,
          rateLimit: rateLimit,
          etag: etag,
          idempotencyKey: idempotencyKey,
          cause: cause,
          causeStackTrace: causeStackTrace,
        ),
      409 when code == ApiErrorCode.idempotencyAnswerUnavailable =>
        IdempotentAnswerUnavailableException(
          errors: errors,
          metadata: metadata,
          retryAfter: retryAfter,
          requestId: requestId,
          rateLimit: rateLimit,
          etag: etag,
          idempotencyKey: idempotencyKey,
          cause: cause,
          causeStackTrace: causeStackTrace,
        ),
      409 => ConflictException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      412 => PreconditionFailedException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      413 => PayloadTooLargeException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      429 => RateLimitException(
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      >= 500 && < 600 => ServerException(
        status,
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
      _ => ApiException(
        status,
        errors: errors,
        metadata: metadata,
        retryAfter: retryAfter,
        requestId: requestId,
        rateLimit: rateLimit,
        etag: etag,
        idempotencyKey: idempotencyKey,
        cause: cause,
        causeStackTrace: causeStackTrace,
      ),
    };
  }

  /// The HTTP status the answer arrived with, a Data API's success status included.
  final int status;

  /// Every entry of the failure envelope, in the order the API found them, empty where the answer
  /// carried no envelope it could be read from.
  final List<ErrorEntry> errors;

  /// The answer's `extensions.metadata` exactly as sent, or `null` where it carries none.
  ///
  /// It tells apart two answers that share a status and a code: a 409 refused by a lock names the
  /// member holding it at `holder.id`, and one refused because another write landed first names
  /// nothing.
  final Object? metadata;

  /// The whole seconds the answer's `Retry-After` named, whatever its status, an HTTP date read as
  /// the seconds to it rounded up, or `null` where it named none: what a caller schedules its next
  /// call from where the client did not wait.
  final Duration? retryAfter;

  /// The answer's `X-Request-Id` exactly as sent, the one thing a caller quotes to support, or
  /// `null` where it sent none.
  final String? requestId;

  /// The state the answer's `RateLimit-Policy` and `RateLimit` describe, or `null` where they
  /// describe none.
  final RateLimitState? rateLimit;

  /// The answer's `ETag` exactly as sent, or `null` where it sent none.
  ///
  /// On a 412 it is the resource's tag now, and not one its caller has read.
  final String? etag;

  DateTime? _answeredAt;
  bool _actsAsMember = false;
  bool _requiresSecretKey = false;

  /// The classifying code, which is the first entry's, kept exactly as sent whether or not a
  /// surface declares it, or `null` where the answer carried no entry or its first entry no code.
  ApiErrorCode? get code => errors.isEmpty ? null : errors.first.code;

  /// Returns whether any entry of the answer carries [code], the first or another, since a
  /// refusal may name several at once (`transport.errors.envelope`).
  bool hasCode(ApiErrorCode code) => errors.any((entry) => entry.code == code);

  @override
  String get name => 'ApiError';

  /// The failure as a developer reads it in a log: the status, the code and the first entry's
  /// message, then the next step a caller can take where the status names one.
  ///
  /// For example, `429 TOO_MANY_REQUESTS: Too many requests. Wait 23 seconds before calling
  /// again.`.
  @override
  String get message {
    final text = _described(status, errors);
    final step = nextStep(
      status: status,
      code: code,
      retryAfter: retryAfter,
      rateLimit: rateLimit,
      actsAsMember: _actsAsMember,
      requiresSecretKey: _requiresSecretKey,
      answeredAt: _answeredAt,
    );
    if (step == null) return text;
    final last = text.isEmpty ? '' : text[text.length - 1];
    return '$text${'.!?'.contains(last) && last.isNotEmpty ? ' ' : '. '}$step';
  }
}

/// Returns [error] knowing when its answer arrived, which the wait its message names is counted
/// from, and what its operation declares of the credentials it takes, which sharpens the next step
/// its message names.
@internal
T answeredAs<T extends ApiException>(
  T error, {
  required DateTime answeredAt,
  required bool actsAsMember,
  required bool requiresSecretKey,
}) {
  error
    .._answeredAt = answeredAt
    .._actsAsMember = actsAsMember
    .._requiresSecretKey = requiresSecretKey;
  return error;
}

/// The failure as the API's own words say it: the status, the code, then the first message.
String _described(int status, List<ErrorEntry> errors) {
  final buffer = StringBuffer('$status');
  if (errors.isNotEmpty) {
    final first = errors.first;
    if (first.code case final code?) buffer.write(' $code');
    if (first.message.isNotEmpty) buffer.write(': ${first.message}');
  }
  return buffer.toString();
}
