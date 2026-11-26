import 'dart:convert';

import '../../generated/rest/agent_run_event.dart';
import '../../generated/rest/collab_stream_event.dart';
import '../../generated/streams.dart';
import '../contracts/event_role.dart';
import '../contracts/event_stream_rules.dart';
import '../contracts/framed.dart';
import '../contracts/stream_reading.dart';
import '../contracts/stream_vocabulary.dart';

/// The snapshots every open of a collaboration feed begins with, which are no progress.
const Set<String> collaborationSnapshots = {
  'presence.snapshot',
  'lock.snapshot',
};

/// The live frames of a collaboration feed, which move no position.
const Set<String> collaborationLiveFrames = {
  'presence.join',
  'presence.leave',
  'lock.acquired',
  'lock.released',
  'selection',
  'cursor',
  'draft.update',
  'draft.clear',
};

/// The operations whose stream is an itinerary's or a zone's editor stream, where the reader's own
/// member's `presence.join` is no progress: written by hand beside the collaboration union, since
/// no fact of the model tells one, as both native SDKs write them.
///
/// Every other stream of the union is a list stream, `getOrganizationEvents` and one a later
/// contract adds alike.
const Set<String> editorStreams = {'getItineraryEvents', 'getZoneEvents'};

/// The vocabulary of a stream whose events are [E]: the union they are, which is how both native
/// SDKs key a stream's reading, never the operation that opens it, so a stream of a union this
/// build knows is read by its rules whatever operation a later contract opens it with.
StreamVocabulary vocabularyOf<E>() => _vocabularyOfUnion(E);

/// The vocabulary of the stream [operationId] opens, for a stream opened by its declaration: the
/// union this build prints its stream with ([streamEventUnions]), or none where it prints no
/// stream for it.
StreamVocabulary vocabularyNamed(String operationId) =>
    _vocabularyOfUnion(streamEventUnions[operationId]);

StreamVocabulary _vocabularyOfUnion(Type? union) {
  if (union == AgentRunEvent) return StreamVocabulary.agentRun;
  if (union == CollabStreamEvent) return StreamVocabulary.collaboration;
  return StreamVocabulary.none;
}

/// Every member this build prints of the union [vocabulary] reads, each by the value naming it
/// ([streamEventMembers]), and none for a stream of no union the client knows.
Set<String> printedMembersOf(StreamVocabulary vocabulary) =>
    switch (vocabulary) {
      StreamVocabulary.agentRun => streamEventMembers[AgentRunEvent],
      StreamVocabulary.collaboration => streamEventMembers[CollabStreamEvent],
      StreamVocabulary.none => null,
    } ??
    const {};

/// Returns how the stream [operationId] opens is read by [vocabulary], each record's value read by
/// [value], or passed over where [value] answers `null`.
///
/// Every member of the stream's union this build prints, [members], the printed ones of
/// [vocabulary]'s union where it is left out, is an ordinary event, handed on and moving the
/// position, unless `sdk/SPEC.md` section 12 names its part (`transport.events.terminal`): an agent
/// run's stream ends on `done`; a stream of the collaboration union reads its snapshots and its
/// live frames apart, by an editor stream's rules where [operationId] is one of [editorStreams]
/// and by a list stream's otherwise; `reconnect` reopens either; and a stream of no vocabulary the
/// client knows is read as a feed, where no event ends it, every record's id moves the position and
/// only `reconnect` is read for what it says. On the first two, a record naming an event that is
/// no member and no part section 12 names is one the build does not print, and is passed over.
StreamReading<E> streamReadingFor<E>(
  String operationId,
  StreamVocabulary vocabulary,
  E? Function(FramedRecord record) value, {
  Set<String>? members,
}) {
  final held = members ?? printedMembersOf(vocabulary);
  if (vocabulary == StreamVocabulary.agentRun) {
    return StreamReading(
      rules: EventStreamRules.agentRun,
      read: (record) {
        final EventRole role;
        switch (record.event) {
          case 'done':
            role = EventRole.end;
          case 'reconnect':
            role = EventRole.reconnect;
          case final String event when held.contains(event):
            role = EventRole.ordinary;
          default:
            return null;
        }
        final read = value(record);
        return read == null ? null : (read, role);
      },
    );
  }
  if (vocabulary == StreamVocabulary.collaboration) {
    return StreamReading(
      rules: editorStreams.contains(operationId)
          ? EventStreamRules.collaborationEditor
          : EventStreamRules.collaborationFeed,
      read: (record) {
        final event = record.event;
        final EventRole role;
        if (event == null) {
          return null;
        } else if (collaborationSnapshots.contains(event)) {
          role = EventRole.openingSnapshot;
        } else if (collaborationLiveFrames.contains(event)) {
          role = EventRole.live;
        } else if (event == 'reconnect') {
          role = EventRole.reconnect;
        } else if (held.contains(event)) {
          role = EventRole.ordinary;
        } else {
          return null;
        }
        final read = value(record);
        return read == null ? null : (read, role);
      },
      arrivingMember: (record) {
        if (record.event != 'presence.join') return null;
        final data = _object(record.data);
        final user = data?['user_id'];
        return user is String ? user : null;
      },
    );
  }
  return StreamReading(
    rules: EventStreamRules.collaborationFeed,
    read: (record) {
      final read = value(record);
      if (read == null) return null;
      return (
        read,
        record.event == 'reconnect' ? EventRole.reconnect : EventRole.ordinary,
      );
    },
  );
}

/// Returns a record's data read as a JSON object with its `event:` name folded in as `type`,
/// whatever the data says there, or `null` where it is no JSON object: the shape every printed
/// stream event decodes from.
Map<String, Object?>? foldedEventData(FramedRecord record) {
  final data = _object(record.data);
  if (data == null) return null;
  final event = record.event;
  return event == null ? data : {...data, 'type': event};
}

Map<String, Object?>? _object(String text) {
  try {
    final decoded = json.decode(text);
    return decoded is Map<String, Object?> ? decoded : null;
  } on FormatException {
    return null;
  }
}
