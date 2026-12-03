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
import 'collab_lock.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame carrying the authoritative set of soft edit locks held on the
/// resource. It is written to a connection when it opens and re-written down
/// that same connection every few seconds, alongside the presence snapshot; it
/// is never broadcast and never replayed.
///
/// A consumer replaces its lock state wholesale from it. That is what lets a
/// badge left behind by a peer who vanished without a clean disconnect clear
/// once their lock lapses, which no acquire or release frame could ever do on
/// its own.
final class CollabLockSnapshotEvent implements CollabStreamEvent {
  /// Creates a `CollabLockSnapshotEvent` from the properties it is given.
  const CollabLockSnapshotEvent({required this.locks});

  /// Always `lock.snapshot` on this event, and the value of the record's
  /// `event:` field. Branch on it to route the event; the enum carries every
  /// type a collaboration stream can send.
  ///
  /// It is always `lock.snapshot`, the value naming this member of its union,
  /// which the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.lockSnapshot;

  /// Every soft edit lock held on the resource. Always an array, empty rather
  /// than null when nothing is locked: a consumer that applies the set
  /// wholesale has to be able to clear its own.
  final core.List<CollabLock> locks;

  /// Reads a `CollabLockSnapshotEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabLockSnapshotEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabLockSnapshotEvent(
      locks: wire.field(map, 'locks', wire.listOf(CollabLock.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'locks': [for (final e0 in locks) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabLockSnapshotEvent && wire.same(other.locks, locks));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(locks)]);
}
