import '../../errors/contracts/error_entry.dart';
import '../contracts/persisted_query_attempt.dart';
import '../contracts/persisted_query_refusal.dart';

/// Returns what the [errors] that answered [attempt] mean, or `null` where none is a refusal: an
/// ordinary error reaches the caller untouched (`transport.data.apq-refusal`).
///
/// It is read before the rule that a Data API answer carrying errors is a failure, since the
/// ordinary answer to a digest the server does not hold yet is one. Any entry may carry the
/// refusal, whatever its place, each spelled by its message alone or by its code, and a declined
/// protocol is read before a request for the document, since a server that does not support
/// persisted queries refuses a registration too. Only a digest-only attempt is asked for its
/// document, and only one is declined by [PersistedQueryRefusal.unsupportedEntries].
PersistedQueryRefusal? readPersistedQueryRefusal(
  List<ErrorEntry> errors,
  PersistedQueryAttempt attempt,
) {
  if (attempt.digest == null) return null;
  final declines = errors.any(
    (entry) =>
        _spells(entry, PersistedQueryRefusal.unsupported) ||
        (attempt.isDigestOnly &&
            PersistedQueryRefusal.unsupportedEntries.any(
              (pair) => pair.$1 == entry.code && pair.$2 == entry.message,
            )),
  );
  if (declines) return PersistedQueryRefusal.unsupported;
  final asks =
      attempt.isDigestOnly &&
      errors.any((entry) => _spells(entry, PersistedQueryRefusal.register));
  return asks ? PersistedQueryRefusal.register : null;
}

bool _spells(ErrorEntry entry, PersistedQueryRefusal refusal) {
  final code = entry.code;
  return refusal.messages.contains(entry.message) ||
      (code != null && refusal.codes.contains(code));
}
