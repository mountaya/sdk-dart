import '../../errors/contracts/mountaya_exception.dart';

/// The media type of a Server-Sent Events stream.
const String eventStreamMediaType = 'text/event-stream';

/// Refuses a buffered request whose `Accept` asks for an event stream, with
/// `ConfigurationException`, before its first attempt (`transport.events.method-refusal`).
///
/// A stream has no end for a buffered read to wait on, so a request whose `Accept` names
/// `text/event-stream` among its media ranges, in any letter case and whatever parameters follow
/// it, is refused and nothing is sent: a stream is opened through the stream methods.
void checkStreamRefusal(String? accept) {
  if (accept == null || !asksForStream(accept)) return;
  throw ConfigurationException(
    'This request asks for `text/event-stream`, which has no end for a buffered call to read to: '
    "open it with `events`, or with the operation's own stream method.",
  );
}

/// Whether an `Accept` value names an event stream among its ranges.
bool asksForStream(String accept) => accept.split(',').any((range) {
  final type = range.split(';').first.trim();
  return type.toLowerCase() == eventStreamMediaType;
});
