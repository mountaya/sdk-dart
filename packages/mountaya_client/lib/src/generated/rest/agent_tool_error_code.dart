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

/// Machine-readable failure code the browser's tool bus emits alongside `error`
/// when a client tool did not succeed. It lets the model branch on the KIND of
/// failure without parsing a human-readable message, which is what makes a
/// recovery hint actionable.
///
/// This is the closed client-tool vocabulary: a client tool reports a failure
/// using one of these codes and no other.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AgentToolErrorCode(core.String value)
    implements core.String {
  /// The person the tool works for stopped it before it finished, such as a
  /// recording they canceled. Nothing failed, so the call is not repeated
  /// unless they ask again.
  static const AgentToolErrorCode canceled = AgentToolErrorCode('canceled');

  /// The caller's capability set does not grant this tool, so it was never
  /// dispatched.
  static const AgentToolErrorCode capabilityDenied = AgentToolErrorCode(
    'capability-denied',
  );

  /// Another collaborator holds the lock on the entity this tool would change.
  static const AgentToolErrorCode collabLocked = AgentToolErrorCode(
    'collab-locked',
  );

  /// The user was asked to confirm a destructive action and declined.
  static const AgentToolErrorCode confirmationDenied = AgentToolErrorCode(
    'confirmation-denied',
  );

  /// The user was asked to confirm a destructive action and the window elapsed
  /// with no answer. Distinct from `confirmation-denied`: nobody refused, so
  /// re-asking is reasonable where re-asking after a refusal is not.
  static const AgentToolErrorCode confirmationTimeout = AgentToolErrorCode(
    'confirmation-timeout',
  );

  /// The change conflicts with the resource's current state.
  static const AgentToolErrorCode conflict = AgentToolErrorCode('conflict');

  /// A verb that only applies to a persisted itinerary was asked for while an
  /// import or suggestion draft owns the editor. Distinct from
  /// `edit-in-progress`, which is a geometry session being armed: this one says
  /// the thing on screen is a proposal, and a proposal has nothing to publish,
  /// copy, or re-shape server-side.
  static const AgentToolErrorCode draftOpen = AgentToolErrorCode('draft-open');

  /// An edit is already in progress on this surface and must be settled first.
  static const AgentToolErrorCode editInProgress = AgentToolErrorCode(
    'edit-in-progress',
  );

  /// The caller may not act on this resource.
  static const AgentToolErrorCode forbidden = AgentToolErrorCode('forbidden');

  /// The tool failed for a reason with no more specific code; the message
  /// carries no internal detail.
  static const AgentToolErrorCode internal = AgentToolErrorCode('internal');

  /// The arguments did not satisfy the tool's schema; the error restates the
  /// accepted shape.
  static const AgentToolErrorCode invalidInput = AgentToolErrorCode(
    'invalid-input',
  );

  /// A ceiling of the account or of the organization's agreement was reached,
  /// such as the itineraries a personal space keeps, the seats, published
  /// itineraries or published zones an agreement allows, or a spent daily bound
  /// or monthly allowance more than a minute from lifting, which happens when
  /// the next day begins in UTC or the organization's next billing period
  /// begins, at the instant the error states. Nothing sent again changes a
  /// ceiling, so the call is not retried.
  static const AgentToolErrorCode limitReached = AgentToolErrorCode(
    'limit-reached',
  );

  /// The named resource does not exist or is not visible to the caller.
  static const AgentToolErrorCode notFound = AgentToolErrorCode('not-found');

  /// The caller exceeded its per-minute limit on requests, which lifts within
  /// the minute, so the call may be retried shortly. A spent monthly allowance
  /// is `limit-reached`, except in the last minute of a billing period, when it
  /// too lifts within the minute and is this.
  static const AgentToolErrorCode rateLimited = AgentToolErrorCode(
    'rate-limited',
  );

  /// The request outlived the budget its route runs under and was abandoned.
  /// Distinct from `rate-limited`: nothing is throttling the caller, so
  /// retrying the same call unchanged fails the same way. The work itself has
  /// to get smaller.
  static const AgentToolErrorCode timeout = AgentToolErrorCode('timeout');

  /// What the tool needs is not available where it runs, such as a position the
  /// device does not give. Distinct from `internal`: nothing broke, and the
  /// same call fails the same way until the device or the page offers it, so
  /// the model says so rather than retrying.
  static const AgentToolErrorCode unavailable = AgentToolErrorCode(
    'unavailable',
  );

  /// No tool is registered under the name the model used.
  static const AgentToolErrorCode unknownTool = AgentToolErrorCode(
    'unknown-tool',
  );

  /// The caller's organization does not hold what the call needs, a product its
  /// agreement does not grant or, for the Data API, a payment method on file.
  /// Every `402` is this: a ceiling is a `429`, and `limit-reached`.
  static const AgentToolErrorCode upgradeRequired = AgentToolErrorCode(
    'upgrade-required',
  );

  /// Reads an `AgentToolErrorCode` from its wire value, which may be one this
  /// build has never seen.
  static AgentToolErrorCode fromJson(core.Object? json) =>
      AgentToolErrorCode(wire.string(json));
}
