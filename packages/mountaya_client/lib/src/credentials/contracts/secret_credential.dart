part of 'credential.dart';

/// A secret key (`sk_`), which mints session tokens and belongs on a server.
///
/// It is reached through the package's barrel by one conditional export that leaves it out of
/// every Flutter build, so an app on a phone has no symbol to name it by (SPEC.md section 4): a
/// Dart server or a command-line tool keeps it. Building one throws `ConfigurationException` where
/// the key is missing, holds a character no header carries, or has the wrong prefix.
@immutable
final class SecretCredential extends Credential {
  /// A secret [key].
  SecretCredential(this.key) : super._() {
    checkCredential(this);
  }

  /// The secret key, sent as `X-API-Key`.
  final String key;

  @override
  bool operator ==(Object other) =>
      other is SecretCredential && other.key == key;

  @override
  int get hashCode => key.hashCode;

  /// The credential as a log may show it: the key by its prefix alone.
  @override
  String toString() => 'SecretCredential(${redactedCredential(key)})';
}
