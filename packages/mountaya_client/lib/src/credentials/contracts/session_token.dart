/// The session token a publishable key carries, and what the client is told of the user it was
/// minted for (SPEC.md section 4).
///
/// The family is closed and never exhaustive: `abstract final` keeps every kind in this library,
/// and a consumer's `switch` over one ends in a default arm.
library;

import 'package:meta/meta.dart';

import '../../generated/rest/session.dart';
import '../rules/project_credential.dart';
import 'session_token_source.dart';

part 'function_session_token.dart';
part 'minted_session_token.dart';
part 'source_session_token.dart';
part 'value_session_token.dart';

/// The session token a publishable key carries: a value, a function read for every request, a
/// source that keeps one fresh, or a session as `postSession` minted it.
///
/// The user an operation acts as is the one its session token was minted for, and no header names
/// one. A token whose user the client is told, [SessionToken.minted] or [SessionToken.source], lets
/// an operation declaring `x-acting-user: required` be refused locally under a token naming none;
/// a token whose user the client is not told is sent for the API to decide.
///
/// A token is read for every request, so a refreshed one reaches the next request without
/// rebuilding the client.
abstract final class SessionToken {
  const SessionToken._();

  /// A token whose user the client is not told, sent as it is.
  const factory SessionToken.value(String token) = ValueSessionToken;

  /// A token [read] answers for every request, or `null` for none, which sends the key alone.
  ///
  /// It is synchronous, since a map's renderer asks for a request's headers and cannot await, and
  /// a token it answers is held to a token's rules at that read. It does not tell the client whom
  /// it names.
  const factory SessionToken.function(String? Function() read) =
      FunctionSessionToken;

  /// A token kept by [source], a `SessionTokenEngine` or any source shaped like it: a request made
  /// while it holds none and reports one on its way waits for it, and the user its snapshot names
  /// decides what an operation acting as a user refuses.
  const factory SessionToken.source(SessionTokenSource source) =
      SourceSessionToken;

  /// The token [session] carries, as `postSession` answered it, naming the user it was minted for
  /// at `user_id`, or no user where that is `null`.
  const factory SessionToken.minted(Session session) = MintedSessionToken;

  /// The token a request sent now would carry, sent as `X-Session-Token`, or `null` where there is
  /// none: a value's or a minted session's own, a function's answer, or a source's snapshot, read
  /// afresh on every read, as both native SDKs read it.
  ///
  /// It is the token as it stands, never held to a token's rules here and never waited for: a
  /// request holds it to them on its way.
  String? get token;
}
