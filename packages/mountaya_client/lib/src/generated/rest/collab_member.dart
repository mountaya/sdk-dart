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

/// One member present in a collaboration session: who they are, and when their
/// session began. It is the entry shape inside a presence snapshot, so a client
/// can render the roster of who else has the resource open.
final class CollabMember {
  /// Creates a `CollabMember` from the properties it is given.
  const CollabMember({required this.user_id, required this.connected_at});

  /// Identifier of the member present in the session.
  final core.String user_id;

  /// When the member's session began. A member with several tabs open appears
  /// once, timed from the earliest of them, so opening a second tab never moves
  /// their displayed join time forward.
  final core.DateTime connected_at;

  /// Reads a `CollabMember` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CollabMember fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabMember(
      user_id: wire.field(map, 'user_id', wire.string),
      connected_at: wire.field(map, 'connected_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'user_id': user_id,
    'connected_at': wire.writeDateTime(connected_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabMember &&
          other.user_id == user_id &&
          other.connected_at == connected_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id, connected_at]);
}
