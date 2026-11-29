// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Discriminator for the kind of frame published on a collaboration stream. It
/// is the `event:` field of each Server-Sent Events record, repeated as the
/// `type` of the decoded frame so a consumer branches on one value.
///
/// It is one vocabulary across all three collaboration streams. Each stream
/// carries a subset of it: only an editor stream carries the presence, cursor,
/// lock and draft frames, only an organization's list stream carries
/// `collection.changed`, and every stream carries `reconnect`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabStreamEventType(core.String value)
    implements core.String {
  /// An itinerary was created, updated, or deleted.
  static const CollabStreamEventType itineraryChanged = CollabStreamEventType(
    'itinerary.changed',
  );

  /// A segment was appended to an itinerary's chain, or updated.
  static const CollabStreamEventType segmentChanged = CollabStreamEventType(
    'segment.changed',
  );

  /// A waypoint of an itinerary was created, updated, or deleted.
  static const CollabStreamEventType waypointChanged = CollabStreamEventType(
    'waypoint.changed',
  );

  /// A zone was created, updated, or deleted.
  static const CollabStreamEventType zoneChanged = CollabStreamEventType(
    'zone.changed',
  );

  /// A collection was created, updated, or deleted, or a resource entered or
  /// left one.
  static const CollabStreamEventType collectionChanged = CollabStreamEventType(
    'collection.changed',
  );

  /// The authoritative set of members present, sent on connect and re-sent
  /// periodically.
  static const CollabStreamEventType presenceSnapshot = CollabStreamEventType(
    'presence.snapshot',
  );

  /// A member opened their first connection to the session.
  static const CollabStreamEventType presenceJoin = CollabStreamEventType(
    'presence.join',
  );

  /// A member closed their last connection to the session.
  static const CollabStreamEventType presenceLeave = CollabStreamEventType(
    'presence.leave',
  );

  /// The authoritative set of soft edit locks held, sent on connect and re-sent
  /// periodically.
  static const CollabStreamEventType lockSnapshot = CollabStreamEventType(
    'lock.snapshot',
  );

  /// A member took the soft edit lock on an entity.
  static const CollabStreamEventType lockAcquired = CollabStreamEventType(
    'lock.acquired',
  );

  /// A member released the soft edit lock on an entity.
  static const CollabStreamEventType lockReleased = CollabStreamEventType(
    'lock.released',
  );

  /// A member's current selection, or its clear.
  static const CollabStreamEventType selection = CollabStreamEventType(
    'selection',
  );

  /// A member's cursor position on the map, or its clear.
  static const CollabStreamEventType cursor = CollabStreamEventType('cursor');

  /// A member's uncommitted draft of an entity they are editing under its lock.
  static const CollabStreamEventType draftUpdate = CollabStreamEventType(
    'draft.update',
  );

  /// A member's clear of their uncommitted draft for an entity.
  static const CollabStreamEventType draftClear = CollabStreamEventType(
    'draft.clear',
  );

  /// The credential the stream was opened with ended, so the stream closes;
  /// reopen it with a fresh session token and `Last-Event-ID`.
  static const CollabStreamEventType reconnect = CollabStreamEventType(
    'reconnect',
  );

  /// Reads a `CollabStreamEventType` from its wire value, which may be one this
  /// build has never seen.
  static CollabStreamEventType fromJson(core.Object? json) =>
      CollabStreamEventType(wire.string(json));
}
