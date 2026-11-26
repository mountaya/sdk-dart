part of 'session_token.dart';

/// A session token given as a value, whose user the client is not told.
@immutable
final class ValueSessionToken extends SessionToken {
  /// A token of [token].
  const ValueSessionToken(this.token) : super._();

  /// The token, sent as `X-Session-Token`.
  @override
  final String token;

  @override
  bool operator ==(Object other) =>
      other is ValueSessionToken && other.token == token;

  @override
  int get hashCode => token.hashCode;

  /// The token as a log may show it: by its prefix alone.
  @override
  String toString() => 'SessionToken.value(${redactedCredential(token)})';
}
