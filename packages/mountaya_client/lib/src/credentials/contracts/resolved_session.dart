import 'package:meta/meta.dart';

/// A publishable key's session token as one request reads it: the token, what the client is told
/// of its user, and the failure of the mint that left none.
@immutable
final class ResolvedSession {
  /// A token whose user the client is not told: a value or a function's answer.
  const ResolvedSession.unknownUser(this.token)
    : userKnown = false,
      userId = null,
      mintError = null;

  /// A token whose user the client is told, [userId] being `null` for none.
  const ResolvedSession.knownUser(this.token, this.userId, {this.mintError})
    : userKnown = true;

  /// The token the request carries, or `null` where it carries none.
  final String? token;

  /// Whether the client is told the user the token was minted for.
  final bool userKnown;

  /// The user the token was minted for, where [userKnown], `null` being none.
  final String? userId;

  /// The failure of the last mint, where a source holds no token for it.
  final Object? mintError;
}
