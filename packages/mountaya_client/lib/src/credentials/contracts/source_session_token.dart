part of 'session_token.dart';

/// A session token kept by a source that tells of each change, such as a `SessionTokenEngine`.
@immutable
final class SourceSessionToken extends SessionToken {
  /// A token [source] keeps.
  const SourceSessionToken(this.source) : super._();

  /// The source the token is read from.
  final SessionTokenSource source;

  /// The token [source]'s snapshot holds now, or `null` where it holds none.
  @override
  String? get token => source.snapshot.token;

  @override
  bool operator ==(Object other) =>
      other is SourceSessionToken && identical(other.source, source);

  @override
  int get hashCode => identityHashCode(source);

  /// The token as a log may show it: by where it is read from.
  @override
  String toString() => 'SessionToken.source';
}
