import '../../credentials/rules/is_carried_header_value.dart';
import '../../errors/contracts/mountaya_exception.dart';

/// The header a conditional write's tag is sent in.
const String ifMatchHeader = 'If-Match';

/// Returns the tag a call sends on every attempt, exactly as its caller named it, or `null` where
/// it sends none (`transport.conditional.if-match`).
///
/// The client never writes a tag its caller did not name, whatever tag it has seen. A tag that is
/// empty or that no header can carry is refused with `ConfigurationException` before any request;
/// anything else is the API's to judge. An operation that has not [declared] an `If-Match` is sent
/// none, and the tag given to it is not read.
String? conditionalTagFor({required bool declared, required String? given}) {
  if (!declared || given == null) return null;
  if (given.isEmpty || !isCarriedHeaderValue(given)) {
    throw ConfigurationException(
      'The tag is empty, or holds a control character or a character outside ASCII, which no '
      "header carries: pass the resource's `etag` as the API wrote it, or `*`.",
    );
  }
  return given;
}
