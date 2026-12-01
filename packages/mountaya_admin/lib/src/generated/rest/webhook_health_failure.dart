// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_failure_class.dart';
import 'webhook_failure_kind.dart';

/// The failed attempts of one kind in a webhook reliability report.
final class WebhookHealthFailure {
  /// Creates a `WebhookHealthFailure` from the properties it is given.
  const WebhookHealthFailure({
    required this.failure_kind,
    required this.failure_class,
    required this.count,
  });

  /// How the attempts failed.
  final WebhookFailureKind failure_kind;

  /// Whose the failures are, which the kind decides.
  final WebhookFailureClass failure_class;

  /// How many attempts failed this way.
  final core.int count;

  /// Reads a `WebhookHealthFailure` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookHealthFailure fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookHealthFailure(
      failure_kind: wire.field(
        map,
        'failure_kind',
        WebhookFailureKind.fromJson,
      ),
      failure_class: wire.field(
        map,
        'failure_class',
        WebhookFailureClass.fromJson,
      ),
      count: wire.field(map, 'count', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'failure_kind': failure_kind,
    'failure_class': failure_class,
    'count': count,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookHealthFailure &&
          other.failure_kind == failure_kind &&
          other.failure_class == failure_class &&
          other.count == count);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([failure_kind, failure_class, count]);
}
