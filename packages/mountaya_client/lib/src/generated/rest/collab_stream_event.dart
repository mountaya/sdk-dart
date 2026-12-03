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
import 'collab_collection_changed_event.dart';
import 'collab_cursor_event.dart';
import 'collab_draft_clear_event.dart';
import 'collab_draft_update_event.dart';
import 'collab_itinerary_changed_event.dart';
import 'collab_lock_acquired_event.dart';
import 'collab_lock_released_event.dart';
import 'collab_lock_snapshot_event.dart';
import 'collab_presence_join_event.dart';
import 'collab_presence_leave_event.dart';
import 'collab_presence_snapshot_event.dart';
import 'collab_reconnect_event.dart';
import 'collab_segment_changed_event.dart';
import 'collab_selection_event.dart';
import 'collab_waypoint_changed_event.dart';
import 'collab_zone_changed_event.dart';
import 'unknown_collab_stream_event.dart';

/// One decoded frame off a collaboration stream: the `data:` JSON of a
/// Server-Sent Events record, with the record's `event:` type folded in as the
/// `type` discriminator so the frame is self-describing once decoded.
///
/// It is the single source of the vocabulary spoken by all three collaboration
/// streams: an itinerary's editor stream, a zone's editor stream, and an
/// organization's list stream. Each carries only a subset of it. Only an editor
/// stream carries the presence, cursor, lock and draft frames, and only a list
/// stream carries `collection.changed`. A consumer written against the whole
/// union reads any of the three, and each operation lists which frames its own
/// stream can send.
///
/// Two halves behave differently on reconnect. The five change frames are
/// durable: they carry a stream id and are replayed after `Last-Event-ID`. The
/// ten presence, selection, cursor, lock and draft frames are live-only: they
/// carry no id and are never replayed, so a reconnecting client rebuilds that
/// state from the presence and lock snapshots it is sent on connect. The
/// `reconnect` frame that ends a stream when its credential ends carries no id
/// either.
///
/// The event kinds live in CollabStreamEventType, the changed family in
/// CollabChangeKind, and the mutation in CollabChangeAction, so none of the
/// three can drift from the others or from prose.
///
/// Each member names itself by its `type`. A member this build has never seen
/// decodes as `UnknownCollabStreamEvent`, holding the object that arrived, so a
/// member the contract adds decodes in a build made before it and breaks no
/// `switch`.
abstract class CollabStreamEvent {
  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson();

  /// Reads the member the object's `type` names, or an
  /// `UnknownCollabStreamEvent` for one this build has never seen.
  static CollabStreamEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return switch (map['type']) {
      'itinerary.changed' => CollabItineraryChangedEvent.fromJson(map),
      'segment.changed' => CollabSegmentChangedEvent.fromJson(map),
      'waypoint.changed' => CollabWaypointChangedEvent.fromJson(map),
      'zone.changed' => CollabZoneChangedEvent.fromJson(map),
      'collection.changed' => CollabCollectionChangedEvent.fromJson(map),
      'presence.snapshot' => CollabPresenceSnapshotEvent.fromJson(map),
      'presence.join' => CollabPresenceJoinEvent.fromJson(map),
      'presence.leave' => CollabPresenceLeaveEvent.fromJson(map),
      'lock.snapshot' => CollabLockSnapshotEvent.fromJson(map),
      'lock.acquired' => CollabLockAcquiredEvent.fromJson(map),
      'lock.released' => CollabLockReleasedEvent.fromJson(map),
      'selection' => CollabSelectionEvent.fromJson(map),
      'cursor' => CollabCursorEvent.fromJson(map),
      'draft.update' => CollabDraftUpdateEvent.fromJson(map),
      'draft.clear' => CollabDraftClearEvent.fromJson(map),
      'reconnect' => CollabReconnectEvent.fromJson(map),
      _ => UnknownCollabStreamEvent(map),
    };
  }
}
