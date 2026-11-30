// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collab_cursor_signal.dart';
import 'collab_draft_clear_signal.dart';
import 'collab_draft_update_signal.dart';
import 'collab_lock_acquire_signal.dart';
import 'collab_lock_release_signal.dart';
import 'collab_selection_signal.dart';
import 'unknown_collab_signal_params.dart';

/// Parameters for a collaboration signal sent into an itinerary's real-time
/// session. The concrete shape is selected by the `type` discriminator: a
/// selection, a cursor, a lock acquire/release, or a draft update/clear. A user
/// id inside the body is never trusted: the user the session token names is
/// stamped onto every broadcast.
///
/// Each member names itself by its `type`. A member this build has never seen
/// decodes as `UnknownCollabSignalParams`, holding the object that arrived, so
/// a member the contract adds decodes in a build made before it and breaks no
/// `switch`.
abstract class CollabSignalParams {
  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson();

  /// Reads the member the object's `type` names, or an
  /// `UnknownCollabSignalParams` for one this build has never seen.
  static CollabSignalParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return switch (map['type']) {
      'selection' => CollabSelectionSignal.fromJson(map),
      'cursor' => CollabCursorSignal.fromJson(map),
      'lock.acquire' => CollabLockAcquireSignal.fromJson(map),
      'lock.release' => CollabLockReleaseSignal.fromJson(map),
      'draft.update' => CollabDraftUpdateSignal.fromJson(map),
      'draft.clear' => CollabDraftClearSignal.fromJson(map),
      _ => UnknownCollabSignalParams(map),
    };
  }
}
