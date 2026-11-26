/// What the stream runners share: the data each event the fixtures name is written with, a frame
/// as the bytes of a record, and the heartbeat the API writes on every open stream.
library;

import 'dart:convert';

/// The `data:` of a frame of each event the stream fixtures name, as the API writes it.
const Map<String, String> frameData = {
  'message-delta': '{"text":"The"}',
  'message': '{"content":"The second day is the long one.","message_index":0}',
  'reconnect': '{"reason":"credential-expired"}',
  'presence.snapshot': '{"members":[]}',
  'lock.snapshot': '{"locks":[]}',
  'segment.changed':
      '{"action":"updated","actor_id":"2b8d4f19-6a05-4e73-8c1f-9d3b7e05a24c",'
      '"id":"c1f0a3d2-5b7e-4a86-9f21-3e4d5c6b7a80",'
      '"itinerary_id":"8f14e45f-ceea-467a-9575-3f1b1a2d9c47",'
      '"kind":"segment","occurred_at":"2026-05-12T09:14:07Z",'
      '"organization_id":"0d9c2b7a-1e4f-4c3b-8a6d-5f7e9b1c2d3e",'
      '"revision":4}',
};

/// The comment the API writes on an open stream every 15 seconds.
final List<int> heartbeat = utf8.encode(': heartbeat\n\n');

/// One frame as the text of a record: its `event:`, its `id:` where it carries one, and its
/// `data:` where it carries any.
String sse({String? event, String? id, String? data}) {
  final buffer = StringBuffer();
  if (event != null) buffer.write('event: $event\n');
  if (id != null) buffer.write('id: $id\n');
  if (data != null) buffer.write('data: $data\n');
  buffer.write('\n');
  return buffer.toString();
}

/// One frame of the reconnect and stall fixtures as the text of a record: the `data` the frame
/// states where it states one, as an event no reader knows does, a `presence.join` naming the
/// member its `userId` names, and otherwise the data the API writes its event with.
String record(Map<String, Object?> frame) {
  final event = frame['event'] as String;
  final data = frame.containsKey('data')
      ? jsonEncode(frame['data'])
      : event == 'presence.join'
      ? jsonEncode({
          'user_id': frame['userId'],
          'connected_at': '2026-05-12T09:14:07Z',
        })
      : frameData[event] ??
            (throw StateError('no data is written for the event `$event`'));
  return sse(event: event, id: frame['id'] as String?, data: data);
}
