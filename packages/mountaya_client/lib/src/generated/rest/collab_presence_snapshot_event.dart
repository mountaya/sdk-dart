// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collab_member.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame carrying the authoritative set of members present in the
/// session, including the caller. It is written to a connection when it opens
/// and re-written down that same connection every few seconds; it is never
/// broadcast and never replayed. The one written on connect can be up to one
/// interval old, and so can miss the caller's own arrival; the next one is
/// current.
///
/// A consumer replaces its roster wholesale from it. That is what lets the
/// avatar of a peer who vanished without a clean disconnect (a killed tab, a
/// dropped network) disappear once its presence lapses, 45 seconds after its
/// stream ends, which no join or leave frame could ever do on its own.
final class CollabPresenceSnapshotEvent implements CollabStreamEvent {
  /// Creates a `CollabPresenceSnapshotEvent` from the properties it is given.
  const CollabPresenceSnapshotEvent({required this.members});

  /// Always `presence.snapshot` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `presence.snapshot`, the value naming this member of its
  /// union, which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.presenceSnapshot;

  /// Every member present, one entry each however many tabs they have open.
  /// Always an array, empty rather than null when nobody is present.
  final core.List<CollabMember> members;

  /// Reads a `CollabPresenceSnapshotEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabPresenceSnapshotEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabPresenceSnapshotEvent(
      members: wire.field(map, 'members', wire.listOf(CollabMember.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'members': [for (final e0 in members) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabPresenceSnapshotEvent &&
          wire.same(other.members, members));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(members)]);
}
