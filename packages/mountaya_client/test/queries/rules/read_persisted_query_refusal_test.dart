import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/queries/contracts/persisted_query_attempt.dart';
import 'package:mountaya_client/src/queries/contracts/persisted_query_refusal.dart';
import 'package:mountaya_client/src/queries/rules/read_persisted_query_refusal.dart';
import 'package:test/test.dart';

/// `transport.data.apq-refusal` reads the answer to a digest-only attempt.
///
/// `CONTRACT-GAPS.md` answers the two attempts it leaves open: one that sent its document beside
/// its digest reads a declined protocol by its spellings and no request for the document, and one
/// that sent no digest reads no refusal at all.
void main() {
  const digest =
      '0f1e2d3c4b5a69788796a5b4c3d2e1f00f1e2d3c4b5a69788796a5b4c3d2e1f0';
  const both = PersistedQueryAttempt(digest: digest, sendsDocument: true);
  const documentAlone = PersistedQueryAttempt(
    digest: null,
    sendsDocument: true,
  );

  test(
    'an attempt that sent its document beside its digest reads a declined protocol by its spellings',
    () {
      expect(
        readPersistedQueryRefusal(const [
          ErrorEntry(message: 'PersistedQueryNotSupported'),
        ], both),
        PersistedQueryRefusal.unsupported,
      );
      expect(
        readPersistedQueryRefusal(const [
          ErrorEntry(
            message: 'persisted queries are not supported',
            code: ApiErrorCode('PERSISTED_QUERY_NOT_SUPPORTED'),
          ),
        ], both),
        PersistedQueryRefusal.unsupported,
      );
    },
  );

  test(
    'an attempt that sent its document beside its digest reads no request for the document',
    () {
      expect(
        readPersistedQueryRefusal(const [
          ErrorEntry(message: 'PersistedQueryNotFound'),
        ], both),
        isNull,
      );
      expect(
        readPersistedQueryRefusal(const [
          ErrorEntry(
            message: 'persisted query not found',
            code: ApiErrorCode('PERSISTED_QUERY_NOT_FOUND'),
          ),
        ], both),
        isNull,
      );
    },
  );

  test(
    'an attempt that sent its document beside its digest reads no operation found as an ordinary error',
    () {
      expect(
        readPersistedQueryRefusal(const [
          ErrorEntry(
            message: 'no operation provided',
            code: ApiErrorCode('GRAPHQL_VALIDATION_FAILED'),
          ),
        ], both),
        isNull,
      );
    },
  );

  test('an attempt that sent no digest reads no refusal at all', () {
    for (final errors in const [
      [ErrorEntry(message: 'PersistedQueryNotFound')],
      [ErrorEntry(message: 'PersistedQueryNotSupported')],
      [
        ErrorEntry(
          message: 'refused',
          code: ApiErrorCode('PERSISTED_QUERY_NOT_SUPPORTED'),
        ),
      ],
      [
        ErrorEntry(
          message: 'no operation provided',
          code: ApiErrorCode('GRAPHQL_VALIDATION_FAILED'),
        ),
      ],
    ]) {
      expect(
        readPersistedQueryRefusal(errors, documentAlone),
        isNull,
        reason: '$errors',
      );
    }
  });
}
