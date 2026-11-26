import 'dart:async';

import '../../abort/contracts/abort_signal.dart';
import '../contracts/resolved_session.dart';
import '../contracts/session_snapshot.dart';
import '../contracts/session_token.dart';
import '../contracts/session_token_source.dart';
import 'project_credential.dart';

/// Returns [token] as a request reads it now: a value as it is, a function by calling it, and a
/// source by [snapshot], or by its own snapshot where none is given.
///
/// A token a function answers or a source holds is held to a token's rules at this read, and
/// refused with `ConfigurationException` where it breaks one; a function answering none, or a
/// source holding none, is a request under the key alone.
ResolvedSession resolveSession(
  SessionToken token, [
  SessionSnapshot? snapshot,
]) {
  switch (token) {
    case ValueSessionToken(:final token):
      return ResolvedSession.unknownUser(token);
    case MintedSessionToken(:final token, :final userId):
      return ResolvedSession.knownUser(token, userId);
    case FunctionSessionToken(:final read):
      final value = read();
      if (value != null) checkSessionToken(value);
      return ResolvedSession.unknownUser(value);
    case SourceSessionToken(:final source):
      final read = snapshot ?? source.snapshot;
      final value = read.token;
      if (value == null) {
        return ResolvedSession.knownUser(null, null, mintError: read.error);
      }
      checkSessionToken(value);
      return ResolvedSession.knownUser(value, read.userId);
    default:
      throw ArgumentError.value(token, 'token', 'no session token');
  }
}

/// Returns the snapshot a request goes out with: the source's own where it holds a token or reports
/// none on its way, and otherwise the first one that does (`transport.session.first-token`).
///
/// The wait is bounded by [signal], which the attempt's budget and the caller's own signal abort:
/// an abort ends the wait with the signal's reason.
Future<SessionSnapshot> awaitFirstToken(
  SessionTokenSource source,
  AbortSignal signal,
) {
  final now = source.snapshot;
  if (now.token != null || !now.isMinting) return Future.value(now);
  final settled = Completer<SessionSnapshot>();
  void Function() removeAbort = () {};
  StreamSubscription<SessionSnapshot>? subscription;
  subscription = source.subscribe().listen((snapshot) {
    if (snapshot.token == null && snapshot.isMinting) return;
    removeAbort();
    unawaited(subscription?.cancel());
    if (!settled.isCompleted) settled.complete(snapshot);
  });
  removeAbort = onAbort(signal, () {
    unawaited(subscription?.cancel());
    if (!settled.isCompleted) {
      settled.completeError(signal.reason ?? StateError('aborted'));
    }
  });
  return settled.future;
}
