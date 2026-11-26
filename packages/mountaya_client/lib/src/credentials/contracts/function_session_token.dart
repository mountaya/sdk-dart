part of 'session_token.dart';

/// A session token read for every request, whose user the client is not told.
@immutable
final class FunctionSessionToken extends SessionToken {
  /// A token [read] answers.
  const FunctionSessionToken(this.read) : super._();

  /// Answers the token a request sends now, or `null` for none.
  final String? Function() read;

  /// What [read] answers now.
  @override
  String? get token => read();

  @override
  bool operator ==(Object other) =>
      other is FunctionSessionToken && identical(other.read, read);

  @override
  int get hashCode => identityHashCode(read);

  /// The token as a log may show it: by where it is read from.
  @override
  String toString() => 'SessionToken.function';
}
