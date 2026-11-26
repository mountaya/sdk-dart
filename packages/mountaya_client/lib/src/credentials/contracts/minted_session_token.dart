part of 'session_token.dart';

/// A session token as `postSession` answered it, naming the user it was minted for at `user_id`,
/// or no user where that is `null`.
@immutable
final class MintedSessionToken extends SessionToken {
  /// The token [session] carries.
  const MintedSessionToken(this.session) : super._();

  /// The session `postSession` answered.
  final Session session;

  /// The token, sent as `X-Session-Token`.
  @override
  String get token => session.token;

  /// When the token expires, the session's `expires_at`.
  DateTime get expiresAt => session.expires_at;

  /// The user the token was minted for, its `user_id`, or `null` where it names none.
  String? get userId => session.user_id;

  @override
  bool operator ==(Object other) =>
      other is MintedSessionToken && other.session == session;

  @override
  int get hashCode => session.hashCode;

  /// The token as a log may show it: by its prefix alone, and nothing else of the session.
  @override
  String toString() => 'SessionToken.minted(${redactedCredential(token)})';
}
