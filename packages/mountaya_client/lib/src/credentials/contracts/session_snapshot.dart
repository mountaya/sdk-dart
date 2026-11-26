import 'package:meta/meta.dart';

import '../rules/project_credential.dart';

/// What a session source holds at one moment, as one value replaced on every change rather than
/// changed in place (SPEC.md section 4).
@immutable
final class SessionSnapshot {
  /// A snapshot holding [token], each other part `null` or `false` where it holds none.
  const SessionSnapshot({
    this.token,
    this.expiresAt,
    this.userId,
    this.isMinting = false,
    this.error,
  });

  /// The session token, or `null` where the source holds none.
  final String? token;

  /// When the token expires, or `null` where the source does not know.
  final DateTime? expiresAt;

  /// The user the token was minted for, or `null` where it was minted for none, which refuses an
  /// operation that acts as a user before any request.
  final String? userId;

  /// Whether a mint is on its way: a request made while the source holds no token waits for it.
  final bool isMinting;

  /// The last mint's failure, or `null` where the last one succeeded: an operation that requires a
  /// session, refused for want of a token, carries it as its cause.
  final Object? error;

  /// Two snapshots are equal where they hold the same token, expiry and user, and agree on whether
  /// a mint is on its way and whether the last one failed.
  @override
  bool operator ==(Object other) =>
      other is SessionSnapshot &&
      other.token == token &&
      other.expiresAt == expiresAt &&
      other.userId == userId &&
      other.isMinting == isMinting &&
      (other.error == null) == (error == null);

  @override
  int get hashCode =>
      Object.hash(token, expiresAt, userId, isMinting, error == null);

  /// The snapshot as a log may show it: the token by its prefix alone, and nothing of the user.
  @override
  String toString() {
    final buffer = StringBuffer('SessionSnapshot(token: ')
      ..write(token == null ? 'null' : redactedCredential(token ?? ''));
    if (expiresAt case final expiry?) {
      buffer.write(', expiresAt: ${expiry.toUtc().toIso8601String()}');
    }
    if (isMinting) buffer.write(', isMinting: true');
    if (error != null) buffer.write(', failed');
    buffer.write(')');
    return buffer.toString();
  }
}
