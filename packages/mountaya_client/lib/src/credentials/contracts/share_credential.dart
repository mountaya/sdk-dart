part of 'credential.dart';

/// A share-link visitor's token (`share_`), which reads a shared resource and writes nothing.
///
/// A share link that rides the visitor's own session asks for the visitor's cookies, which
/// [cookies] answers. Only a request under this token, to an operation that takes a credential,
/// carries them, and a read that declares no share token is sent the cookies alone and not the
/// token. No cookie comes from anywhere ambient. Building one throws `ConfigurationException` where
/// the token is missing, holds a character no header carries, or has the wrong prefix.
@immutable
final class ShareCredential extends Credential {
  /// A share [token], with the source of the visitor's [cookies] where the link asks for them.
  ShareCredential({required this.token, this.cookies}) : super._() {
    checkCredential(this);
  }

  /// The share token, sent as `X-Share-Token`.
  final String token;

  /// The source of the visitor's `Cookie`, or `null` where the link asks for none.
  final CookieSource? cookies;

  @override
  bool operator ==(Object other) =>
      other is ShareCredential &&
      other.token == token &&
      identical(other.cookies, cookies);

  @override
  int get hashCode => Object.hash(token, identityHashCode(cookies));

  /// The credential as a log may show it: the token by its prefix alone, and whether it reads
  /// cookies.
  @override
  String toString() =>
      'ShareCredential(${redactedCredential(token)}${cookies == null ? '' : ', cookies'})';
}
