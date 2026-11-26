import '../../errors/contracts/mountaya_exception.dart';
import '../contracts/event_stream_rules.dart';

/// Whether an open that failed with [error] ends a stream read by [rules]
/// (`transport.events.open-errors`).
///
/// A 4xx other than a 429 ends the stream, because opening again repeats the answer, and so does a
/// credential refused locally. A 429, a 503, a 504 and a dropped connection reopen it. Every other
/// 5xx is read per stream: a collaboration feed reopens on each, and an agent run's stream ends on
/// each.
bool openFailureEnds(MountayaException error, EventStreamRules rules) {
  if (error is ConnectionException) return false;
  if (error is ApiException) {
    final status = error.status;
    if (status == 429 || status == 503 || status == 504) return false;
    if (status >= 500 && status <= 599) return rules.endsOnServerError;
    return true;
  }
  return true;
}
