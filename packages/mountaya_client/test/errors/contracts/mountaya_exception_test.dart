import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

void main() {
  test('a message ends on the next step its status names', () {
    expect(
      PreconditionFailedException(
        errors: const [
          ErrorEntry(
            message: 'The tag is stale',
            code: ApiErrorCode.preconditionFailed,
          ),
        ],
      ).message,
      '412 PRECONDITION_FAILED: The tag is stale. The resource changed since the etag this write '
      'names was read: read it again, and decide what the write should be now.',
    );
    expect(
      RateLimitException(
        errors: const [
          ErrorEntry(
            message: 'Too many requests.',
            code: ApiErrorCode.tooManyRequests,
          ),
        ],
        retryAfter: const Duration(seconds: 23),
      ).message,
      '429 TOO_MANY_REQUESTS: Too many requests. Wait 23 seconds before calling again.',
    );
    expect(
      RateLimitException(
        errors: const [
          ErrorEntry(message: 'Seats used up', code: ApiErrorCode.limitReached),
        ],
      ).message,
      startsWith('429 LIMIT_REACHED: Seats used up. No wait lifts a ceiling'),
    );
    expect(NotFoundException().message, '404');
  });

  test('a 429 for a spent monthly allowance names when it renews', () {
    final error = RateLimitException(
      retryAfter: const Duration(seconds: 3600),
      rateLimit: const RateLimitState([
        RateLimitPolicy(name: 'minute', quota: 60, remaining: 12),
        RateLimitPolicy(name: 'month', quota: 100, remaining: 0),
      ]),
    );
    expect(
      error.message,
      "429. The organization's monthly allowance on this API is spent: it renews when the next "
      'billing period begins in 3600 seconds, so this call is not repeated before then. A larger '
      "allowance is set in the organization's agreement with Mountaya "
      '(https://mountaya.com/en/contact/).',
    );
  });

  test('a log shows the contract name, never the class name', () {
    expect(
      ConnectionException().toString(),
      'ConnectionError: the request never arrived',
    );
    expect(
      ConfigurationException('No credential.').toString(),
      'ConfigurationError: No credential.',
    );
  });

  test('of places each status on its row', () {
    expect(ApiException.of(409).name, 'ConflictError');
    expect(ApiException.of(200).name, 'DataError');
    expect(ApiException.of(302).name, 'ApiError');
    expect(ApiException.of(599), isA<ServerException>());
  });

  test('a server or data failure is refused outside its range', () {
    expect(() => ServerException(404), throwsArgumentError);
    expect(() => DataException(status: 500), throwsArgumentError);
  });

  test('a selection failure names the field by its path', () {
    expect(
      SelectionException(const [
        'routes',
        'nope',
      ], reason: 'no such field').message,
      '`routes.nope`: no such field',
    );
  });
}
