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

/// What a typed webhook event says about its object: the object as its type
/// carries it, `O`, and the former value of each field its change moved, `P`,
/// which is `Never` for a type whose change moves none.
final class WebhookEventPayloadData<O, P> {
  /// The data of [object], with the [previous_attributes] its change moved.
  const WebhookEventPayloadData({required this.object, this.previous_attributes});

  /// The object once the change was made, as lean as its kind allows:
  /// identifiers and bounded figures, never geometry, a file or a credential.
  /// For a type ending in `deleted`, `revoked`, `removed` or `detached`, the
  /// object as it was, its `status` and every other member included. Where the
  /// object carries a `version`, a delete is its last version change: the
  /// `deleted` event carries a version past the last the object held, so a
  /// receiver that applies an event only when its `version` is newer applies
  /// the delete too, and never an event that arrives after it. Its `object`
  /// names its kind, which is the family of the event's type.
  final O object;

  /// The fields of `data.object` the change moved, each with the value it held
  /// before. Present on the types whose entry in `webhooks` says so, such as
  /// `organization.member.updated`, which carries the member's former `role`. A
  /// field that did not move is not in it.
  ///
  /// It is always `null` where `P` is `Never`, a type whose change moves no
  /// field.
  final P? previous_attributes;

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEventPayloadData<O, P> &&
          other.object == object &&
          other.previous_attributes == previous_attributes);

  @core.override
  core.int get hashCode => core.Object.hash(object, previous_attributes);
}
