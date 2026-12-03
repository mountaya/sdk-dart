// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_type.dart';

/// A public webhook event type, as `getWebhookEventTypes` lists it.
final class WebhookEventCatalogEntry {
  /// Creates a `WebhookEventCatalogEntry` from the properties it is given.
  const WebhookEventCatalogEntry({
    required this.type,
    required this.family,
    required this.summary,
    required this.description,
  });

  /// The event type.
  final WebhookEventType type;

  /// The type's family: the type without what happened, which names the kind of
  /// object `data.object` holds. `enabled_events` takes a family followed by
  /// `.*` for every type of it.
  final core.String family;

  /// What happened, in one line of at most 120 characters.
  final core.String summary;

  /// When the event is recorded, as this document's entry for the type says.
  /// Mountaya writes it rather than an organization, so the 100-character
  /// ceiling of a description an organization writes does not apply to it; it
  /// holds at most 2000 characters.
  final core.String description;

  /// Reads a `WebhookEventCatalogEntry` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEventCatalogEntry fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEventCatalogEntry(
      type: wire.field(map, 'type', WebhookEventType.fromJson),
      family: wire.field(map, 'family', wire.string),
      summary: wire.field(map, 'summary', wire.string),
      description: wire.field(map, 'description', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'family': family,
    'summary': summary,
    'description': description,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEventCatalogEntry &&
          other.type == type &&
          other.family == family &&
          other.summary == summary &&
          other.description == description);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([type, family, summary, description]);
}
