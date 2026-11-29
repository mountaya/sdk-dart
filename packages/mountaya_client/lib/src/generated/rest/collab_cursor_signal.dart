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
import 'collab_position.dart';
import 'collab_signal_params.dart';
import 'collab_signal_type.dart';

/// Collaboration signal broadcasting the caller's cursor position to the other
/// members viewing the itinerary, and back to the caller's own connections. A
/// null position clears it. The server stamps the caller's user id onto the
/// broadcast; a client-supplied user id is never trusted.
final class CollabCursorSignal implements CollabSignalParams {
  /// Creates a `CollabCursorSignal` from the properties it is given.
  const CollabCursorSignal({required this.position});

  /// Always `cursor` on this signal, and what the server routes it on. The enum
  /// carries every signal a client may send on a collaboration session.
  ///
  /// It is always `cursor`, the value naming this member of its union, which
  /// the type writes itself.
  CollabSignalType get type => CollabSignalType.cursor;

  /// The cursor position, or null to clear the caller's cursor.
  final CollabPosition? position;

  /// Reads a `CollabCursorSignal` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabCursorSignal fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabCursorSignal(
      position: wire.fieldOrNull(map, 'position', CollabPosition.fromJson),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'position': position?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabCursorSignal && other.position == position);

  @core.override
  core.int get hashCode => core.Object.hashAll([position]);
}
