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
import 'collab_selection_ref.dart';
import 'collab_stream_event.dart';
import 'collab_stream_event_type.dart';

/// Stream frame carrying a member's current selection, so the other members can
/// highlight what their peer is looking at. It is the broadcast of a selection
/// signal, with the sender's identity stamped on by the server rather than
/// taken from what the client sent.
///
/// It is live-only: it carries no stream id and is never replayed, so a
/// reconnecting client learns selections again only as they next move.
final class CollabSelectionEvent implements CollabStreamEvent {
  /// Creates a `CollabSelectionEvent` from the properties it is given.
  const CollabSelectionEvent({required this.user_id, required this.selection});

  /// Always `selection` on this event, and the value of the record's `event:`
  /// field. Branch on it to route the event; the enum carries every type a
  /// collaboration stream can send.
  ///
  /// It is always `selection`, the value naming this member of its union, which
  /// the type writes itself.
  CollabStreamEventType get type => CollabStreamEventType.selection;

  /// Identifier of the member whose selection this is.
  final core.String user_id;

  /// The member's selected entity, or null when they cleared it.
  final CollabSelectionRef? selection;

  /// Reads a `CollabSelectionEvent` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabSelectionEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabSelectionEvent(
      user_id: wire.field(map, 'user_id', wire.string),
      selection: wire.fieldOrNull(
        map,
        'selection',
        CollabSelectionRef.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'user_id': user_id,
    'selection': selection?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabSelectionEvent &&
          other.user_id == user_id &&
          other.selection == selection);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id, selection]);
}
