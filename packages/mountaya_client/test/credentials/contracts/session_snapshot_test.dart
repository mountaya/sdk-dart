import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

/// `CONTRACT-GAPS.md`, `transport.session.observable` and `transport.credentials`: what makes two
/// snapshots one, and what a log is shown of one.
void main() {
  final expiry = DateTime.utc(2026, 11, 22, 12);

  test(
    'two snapshots are one where token, expiry, user, minting and a failure agree',
    () {
      final failed = SessionSnapshot(
        token: 'sess_a',
        expiresAt: expiry,
        userId: 'u1',
        error: StateError('the endpoint is down'),
      );
      expect(
        failed,
        SessionSnapshot(
          token: 'sess_a',
          expiresAt: expiry,
          userId: 'u1',
          error: TimeoutException('another failure'),
        ),
      );
      for (final other in [
        SessionSnapshot(token: 'sess_a', expiresAt: expiry, userId: 'u1'),
        SessionSnapshot(
          token: 'sess_a',
          expiresAt: expiry,
          userId: 'u2',
          error: failed.error,
        ),
        SessionSnapshot(
          token: 'sess_a',
          expiresAt: expiry,
          userId: 'u1',
          isMinting: true,
          error: failed.error,
        ),
      ]) {
        expect(failed, isNot(other), reason: '$other');
      }
    },
  );

  test('prints its token by its prefix alone, and nothing of its user', () {
    expect(
      SessionSnapshot(
        token: 'sess_secret',
        expiresAt: expiry,
        userId: 'u1',
      ).toString(),
      'SessionSnapshot(token: sess_…, expiresAt: 2026-11-22T12:00:00.000Z)',
    );
  });
}
