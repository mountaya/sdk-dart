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

/// Discriminator for the kind of event published on an agent run's event
/// stream. It is the `event:` field of each Server-Sent Events frame.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentRunEventType(core.String value)
    implements core.String {
  /// One incremental piece of streamed assistant text.
  static const AgentRunEventType messageDelta = AgentRunEventType(
    'message-delta',
  );

  /// A complete assistant message.
  static const AgentRunEventType message = AgentRunEventType('message');

  /// A client tool the browser must execute, with its tool call id, name, and
  /// raw arguments.
  static const AgentRunEventType toolCall = AgentRunEventType('tool-call');

  /// The outcome of a tool (server- or client-side), for display.
  static const AgentRunEventType toolResult = AgentRunEventType('tool-result');

  /// A destructive server tool is waiting for the caller's confirmation before
  /// it runs.
  static const AgentRunEventType confirmRequired = AgentRunEventType(
    'confirm-required',
  );

  /// A call's answer never arrived within two minutes, a client tool's result
  /// or the decision on a destructive tool's confirmation, and the run moved
  /// on.
  static const AgentRunEventType toolAbandoned = AgentRunEventType(
    'tool-abandoned',
  );

  /// The run answered while success criteria its retrieved skills promised are
  /// not backed by the workspace. Informational and never terminal.
  static const AgentRunEventType checksUnmet = AgentRunEventType(
    'checks-unmet',
  );

  /// The run finished a turn and awaits the next user message.
  static const AgentRunEventType awaitingInput = AgentRunEventType(
    'awaiting-input',
  );

  /// A per-run ceiling, 24 provider turns or $5.00 of estimated spend, was
  /// reached and the run will not continue.
  static const AgentRunEventType budgetExhausted = AgentRunEventType(
    'budget-exhausted',
  );

  /// A turn-level error surfaced to the caller.
  static const AgentRunEventType error = AgentRunEventType('error');

  /// The terminal event for a run that has finished, carrying how it ended.
  static const AgentRunEventType done = AgentRunEventType('done');

  /// The credential the stream was opened with ended, so the stream closes
  /// while the run goes on; reopen it with a fresh session token and
  /// `Last-Event-ID`.
  static const AgentRunEventType reconnect = AgentRunEventType('reconnect');

  /// Reads an `AgentRunEventType` from its wire value, which may be one this
  /// build has never seen.
  static AgentRunEventType fromJson(core.Object? json) =>
      AgentRunEventType(wire.string(json));
}
