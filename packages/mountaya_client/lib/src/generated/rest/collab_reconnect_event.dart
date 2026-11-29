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
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';
import 'stream_reconnect_reason.dart';

/// Stream frame ending the stream because the credential it was opened with has
/// ended, the session token having reached its expiry or the key having been
/// revoked, or because the server could not keep delivering it. It is the last
/// frame on the stream, and it is not a failure: reopen the stream at once with
/// `Last-Event-ID`, and a fresh session token where the credential ended, and
/// the durable frames written in between are replayed. A reopen answered `401`
/// means the credential itself is gone, and the stream ends there.
///
/// It carries no id and is never replayed.
final class CollabReconnectEvent implements CollabStreamEvent {
  /// Creates a `CollabReconnectEvent` from the properties it is given.
  const CollabReconnectEvent({required this.reason});

  /// Always `reconnect` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type a
  /// collaboration stream can send.
  ///
  /// It is always `reconnect`, the value naming this member of its union, which
  /// the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.reconnect;

  /// Which way the stream ended: how the credential ended, or `interrupted`.
  final StreamReconnectReason reason;

  /// Reads a `CollabReconnectEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabReconnectEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabReconnectEvent(
      reason: wire.field(map, 'reason', StreamReconnectReason.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'reason': reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabReconnectEvent && other.reason == reason);

  @core.override
  core.int get hashCode => core.Object.hashAll([reason]);
}
