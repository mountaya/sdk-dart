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

import 'webhook_event.dart';

/// A webhook event this build cannot type: one of a type it does not know,
/// which a later contract adds, or one whose payload its types do not read, as
/// the contract's envelope holds it.
final class UnknownWebhookEvent extends WebhookEvent {
  /// An event of [envelope].
  const UnknownWebhookEvent({required super.envelope});
}
