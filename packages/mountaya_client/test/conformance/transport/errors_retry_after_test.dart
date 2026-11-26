import 'package:mountaya_client/src/retry/rules/parse_retry_after.dart';
import 'package:mountaya_tool/conformance.dart';

/// `transport.errors.retry-after`: the case's header read against its clock, answered with the
/// whole seconds it names, or null where it is ignored.
void main() {
  conformance('transport.errors.retry-after', (c) {
    final input = c.inputMap;
    final now = DateTime.fromMillisecondsSinceEpoch(
      (input['nowMs'] as num).toInt(),
      isUtc: true,
    );
    final wait = parseRetryAfter(input['header'] as String, now);
    expectAgrees(wait?.inSeconds, c.expect);
  });
}
