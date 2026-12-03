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

/// Parameters for creating a new itinerary.
final class ItineraryCreateParams {
  /// Creates an `ItineraryCreateParams` from the properties it is given.
  const ItineraryCreateParams({
    required this.activity_id,
    this.description,
    required this.is_private,
    required this.name,
    this.organization_id,
  });

  /// Identifier of the activity type for the whole itinerary, one
  /// `getActivities` lists; any other identifier is a `400`. Set at creation
  /// and immutable; every segment shares this activity.
  final core.String activity_id;

  /// Free-text description of the itinerary, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit it, or send one that trims to nothing, to create the itinerary
  /// without one.
  final core.String? description;

  /// Whether the itinerary is private. A private itinerary is reached only with
  /// the key of the organization that owns it, so a private personal itinerary,
  /// owned by no organization, is reached by no key. A public itinerary is
  /// readable by id, read-only, by any publishable key, as last published, and
  /// it is listed only in its own organization's listings. A share token
  /// reaches only what its link names, the itinerary or a collection holding
  /// it, and reaches it whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization. Privacy is read from the
  /// draft, so a change takes effect at once rather than at the next publish.
  final core.bool is_private;

  /// Display name of the itinerary, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Refused with a `409` when another itinerary in the
  /// organization already carries it; names are compared exactly after
  /// trimming, case included. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// Identifier of the organization that will own the itinerary. It must be the
  /// key's organization; omitted, it is that organization.
  final core.String? organization_id;

  /// Reads an `ItineraryCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryCreateParams(
      activity_id: wire.field(map, 'activity_id', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity_id': activity_id,
    'description': ?description,
    'is_private': is_private,
    'name': name,
    'organization_id': ?organization_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryCreateParams &&
          other.activity_id == activity_id &&
          other.description == description &&
          other.is_private == is_private &&
          other.name == name &&
          other.organization_id == organization_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity_id,
    description,
    is_private,
    name,
    organization_id,
  ]);
}
