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

/// Stream frame announcing that a member opened the session. It is broadcast to
/// the other members only on that member's FIRST connection, so opening a
/// second tab announces nothing.
///
/// It is a delta between snapshots and can only ever add to a roster; the
/// authoritative set is the presence snapshot.
final class CollabPresenceJoinEvent implements CollabStreamEvent {
  /// Creates a `CollabPresenceJoinEvent` from the properties it is given.
  const CollabPresenceJoinEvent({
    required this.user_id,
    required this.connected_at,
  });

  /// Always `presence.join` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `presence.join`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.presenceJoin;

  /// Identifier of the member who joined.
  final core.String user_id;

  /// When the member's session began. Their entry in later presence snapshots
  /// carries the same instant for as long as this first connection stays open;
  /// if it closes while another of theirs stays, the entry moves to the
  /// earliest connection still open.
  final core.DateTime connected_at;

  /// Reads a `CollabPresenceJoinEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabPresenceJoinEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabPresenceJoinEvent(
      user_id: wire.field(map, 'user_id', wire.string),
      connected_at: wire.field(map, 'connected_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'user_id': user_id,
    'connected_at': wire.writeDateTime(connected_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabPresenceJoinEvent &&
          other.user_id == user_id &&
          other.connected_at == connected_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id, connected_at]);
}
