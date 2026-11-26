import '../../errors/contracts/error_entry.dart';
import '../contracts/persisted_query_attempt.dart';
import '../contracts/persisted_query_refusal.dart';
import '../rules/read_persisted_query_refusal.dart';

/// What a transport knows, for its lifetime, of whether the server takes automatic persisted
/// queries, and so what each operation's first attempt sends.
///
/// A declined protocol is remembered for the transport's lifetime, so it is not probed again. A
/// digest the server asked to have registered, and a digest that could not be computed, are
/// remembered by nothing: memoising a failure turns one bad moment into a permanent opt-out.
final class PersistedQuerySupport {
  /// Support not yet declined.
  PersistedQuerySupport();

  bool _declined = false;

  /// Whether the server answered that it does not implement persisted queries.
  bool get isDeclined => _declined;

  /// Returns what an operation's first attempt sends: its digest alone where the digest was
  /// computed and the protocol is not declined, and its document alone otherwise.
  ///
  /// [digest] is `null` where the digest could not be computed, which sends the document in full
  /// rather than a substitute the server would refuse.
  PersistedQueryAttempt firstAttempt(String? digest) =>
      digest == null || _declined
      ? const PersistedQueryAttempt(digest: null, sendsDocument: true)
      : PersistedQueryAttempt(digest: digest, sendsDocument: false);

  /// Returns what the [errors] that answered [attempt] mean, and declines the protocol for the rest
  /// of the transport's lifetime where they say it is not implemented.
  PersistedQueryRefusal? read(
    List<ErrorEntry> errors,
    PersistedQueryAttempt attempt,
  ) {
    final refusal = readPersistedQueryRefusal(errors, attempt);
    if (refusal == PersistedQueryRefusal.unsupported) _declined = true;
    return refusal;
  }
}
