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
import 'collab_selection_ref.dart';
import 'collab_signal_params.dart';
import 'collab_signal_type.dart';

/// Collaboration signal broadcasting the caller's current selection to the
/// other members viewing the itinerary, and back to the caller's own
/// connections. A null selection clears it. The server stamps the caller's user
/// id onto the broadcast; a client-supplied user id is never trusted.
final class CollabSelectionSignal implements CollabSignalParams {
  /// Creates a `CollabSelectionSignal` from the properties it is given.
  const CollabSelectionSignal({required this.selection});

  /// Always `selection` on this signal, and what the server routes it on. The
  /// enum carries every signal a client may send on a collaboration session.
  ///
  /// It is always `selection`, the value naming this member of its union, which
  /// the type writes itself.
  CollabSignalType get type => CollabSignalType.selection;

  /// The selected entity, or null to clear the caller's selection.
  final CollabSelectionRef? selection;

  /// Reads a `CollabSelectionSignal` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollabSelectionSignal fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollabSelectionSignal(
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
    'selection': selection?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollabSelectionSignal && other.selection == selection);

  @core.override
  core.int get hashCode => core.Object.hashAll([selection]);
}
