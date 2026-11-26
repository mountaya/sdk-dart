import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

/// A source whose snapshot the test sets.
final class _Source implements SessionTokenSource {
  @override
  SessionSnapshot snapshot = const SessionSnapshot();

  @override
  Stream<SessionSnapshot> subscribe() => const Stream.empty();
}

void main() {
  test('every kind of session token reads the token a request would carry', () {
    final expiry = DateTime.utc(2026, 5, 12);
    final tokens = <SessionToken>[
      const SessionToken.value('sess_value'),
      SessionToken.minted(
        rest_schema.Session(
          token: 'sess_minted',
          expires_at: expiry,
          user_id: 'u',
        ),
      ),
      SessionToken.function(() => 'sess_function'),
      SessionToken.source(
        _Source()..snapshot = const SessionSnapshot(token: 'sess_source'),
      ),
    ];
    expect(
      [for (final token in tokens) token.token],
      ['sess_value', 'sess_minted', 'sess_function', 'sess_source'],
    );
  });

  test("a function's token and a source's are read afresh on every read", () {
    String? current;
    final function = SessionToken.function(() => current);
    final source = _Source();
    final kept = SessionToken.source(source);
    expect(function.token, isNull);
    expect(kept.token, isNull);
    current = 'sess_a';
    source.snapshot = const SessionSnapshot(token: 'sess_b');
    expect(function.token, 'sess_a');
    expect(kept.token, 'sess_b');
  });
}
