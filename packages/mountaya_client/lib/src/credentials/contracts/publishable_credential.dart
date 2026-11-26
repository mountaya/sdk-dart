part of 'credential.dart';

/// A publishable key (`pk_`) and the session token (`sess_`) that accompanies it, where it has
/// one.
///
/// The user an operation acts as is the one the session token was minted for: no header names
/// one. Building one throws `ConfigurationException` where a member is missing, holds a character
/// no header carries, or has the wrong prefix.
@immutable
final class PublishableCredential extends Credential {
  /// A publishable [key], with the [sessionToken] that accompanies it.
  PublishableCredential({required this.key, this.sessionToken}) : super._() {
    checkCredential(this);
  }

  /// The publishable key, sent as `X-API-Key`.
  final String key;

  /// The session token that accompanies the key, sent as `X-Session-Token`, or `null` where it
  /// has none.
  final SessionToken? sessionToken;

  @override
  bool operator ==(Object other) =>
      other is PublishableCredential &&
      other.key == key &&
      other.sessionToken == sessionToken;

  @override
  int get hashCode => Object.hash(key, sessionToken);

  /// The credential as a log may show it: each key and token by its prefix alone.
  @override
  String toString() {
    final token = sessionToken;
    return token == null
        ? 'PublishableCredential(${redactedCredential(key)})'
        : 'PublishableCredential(${redactedCredential(key)}, sessionToken: '
              '${redactedSessionToken(token)})';
  }
}
