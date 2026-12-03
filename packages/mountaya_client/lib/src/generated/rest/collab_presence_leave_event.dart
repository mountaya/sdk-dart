// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame announcing that a member left the session. It is broadcast when
/// that member's LAST connection closes, so closing one of two tabs announces
/// nothing. Each soft lock the member still held is released behind it, one
/// `lock.released` frame each.
///
/// It only arrives for a clean disconnect. A member whose tab was killed or
/// whose network dropped sends nothing, and their avatar clears instead on the
/// first presence snapshot after their presence lapses, 45 seconds after their
/// stream ends.
///
/// The frame carries no timestamp, deliberately. A departure has no join moment
/// to report, and the field that would have carried one is named for the join.
final class CollabPresenceLeaveEvent implements CollabStreamEvent {
  /// Creates a `CollabPresenceLeaveEvent` from the properties it is given.
  const CollabPresenceLeaveEvent({required this.user_id});

  /// Always `presence.leave` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `presence.leave`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.presenceLeave;

  /// Identifier of the member who left.
  final core.String user_id;

  /// Reads a `CollabPresenceLeaveEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabPresenceLeaveEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabPresenceLeaveEvent(
      user_id: wire.field(map, 'user_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'user_id': user_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabPresenceLeaveEvent && other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id]);
}
