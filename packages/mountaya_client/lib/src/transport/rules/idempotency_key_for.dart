import '../../credentials/rules/is_carried_header_value.dart';
import '../../errors/contracts/mountaya_exception.dart';

/// The header a write's key is sent in.
const String idempotencyKeyHeader = 'Idempotency-Key';

/// Returns the key a call sends on every one of its attempts, or `null` where it sends none
/// (`transport.idempotency.key`).
///
/// An operation that declares no key is sent none, the caller's included, which is then not read
/// at all. One that [declared] the header is sent the caller's key as [given], refused with
/// `ConfigurationException` before any request where it is empty or no header can carry it, or
/// else a version 4 UUID [draw] answers once, before the first attempt. Where the runtime offers no
/// cryptographic source, [draw] answers `null` and the call sends none.
String? idempotencyKeyFor({
  required bool declared,
  required String? given,
  required String? Function() draw,
}) {
  if (!declared) return null;
  if (given != null) {
    if (given.isEmpty || !isCarriedHeaderValue(given)) {
      throw ConfigurationException(
        'The idempotency key is empty, or holds a control character or a character outside '
        'ASCII, which no header carries: pass a key such as a UUID.',
      );
    }
    return given;
  }
  return draw()?.toLowerCase();
}
