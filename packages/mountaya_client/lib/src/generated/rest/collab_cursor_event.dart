// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collab_position.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame carrying a member's cursor position on the map, so the other
/// members can render a live pointer for their peer. It is the broadcast of a
/// cursor signal, with the sender's identity stamped on by the server rather
/// than taken from what the client sent.
///
/// It is live-only: it carries no stream id and is never replayed. It is also
/// the highest-rate frame on the stream, so a consumer is expected to throttle
/// what it renders rather than to redraw on each one.
final class CollabCursorEvent implements CollabStreamEvent {
  /// Creates a `CollabCursorEvent` from the properties it is given.
  const CollabCursorEvent({required this.user_id, required this.position});

  /// Always `cursor` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type a
  /// collaboration stream can send.
  ///
  /// It is always `cursor`, the value naming this member of its union, which
  /// the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.cursor;

  /// Identifier of the member whose cursor this is.
  final core.String user_id;

  /// The member's cursor position, or null when their cursor left the canvas.
  final CollabPosition? position;

  /// Reads a `CollabCursorEvent` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabCursorEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabCursorEvent(
      user_id: wire.field(map, 'user_id', wire.string),
      position: wire.fieldOrNull(map, 'position', CollabPosition.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'user_id': user_id,
    'position': position?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabCursorEvent &&
          other.user_id == user_id &&
          other.position == position);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id, position]);
}
