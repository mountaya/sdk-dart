// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Parameters for updating an existing itinerary. Every field is optional: this
/// is a patch, so an omitted field keeps its current value rather than being
/// cleared. Send null to clear the description; an itinerary always carries a
/// name, so a name cannot be cleared.
final class ItineraryUpdateParams {
  /// Creates an `ItineraryUpdateParams` from the properties it is given.
  ///
  /// `description` is a setter, assigned in a cascade after the type is built.
  ItineraryUpdateParams({this.is_private, this.name});

  /// Free-text description of the itinerary, at most 100 characters as sent,
  /// leading and trailing whitespace included; that whitespace is then trimmed.
  /// Omit to keep the current value; `null`, or a value that trims to nothing,
  /// clears it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get description => _description?.value;

  /// Assigns `description`, `null` included, which is then sent.
  set description(core.String? value) =>
      _description = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _description;

  /// Whether the itinerary is private. A private itinerary is reached only with
  /// the key of the organization that owns it, so a private personal itinerary,
  /// owned by no organization, is reached by no key. A public itinerary is
  /// readable by id, read-only, by any publishable key, as last published, and
  /// it is listed only in its own organization's listings. A share token
  /// reaches only what its link names, the itinerary or a collection holding
  /// it, and reaches it whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization. Privacy is read from the
  /// draft, so a change takes effect at once rather than at the next publish.
  /// Omit to keep the current value.
  final core.bool? is_private;

  /// Display name of the itinerary, 2 to 30 characters as sent. Leading and
  /// trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. Omit to keep the current value. Refused with a `409`
  /// when another itinerary in the organization already carries it, names
  /// compared exactly after trimming, case included; sending its current name
  /// again is not a conflict. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String? name;

  /// Reads an `ItineraryUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ItineraryUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = ItineraryUpdateParams(
      is_private: wire.fieldOrNull(map, 'is_private', wire.boolean),
      name: wire.fieldOrNull(map, 'name', wire.string),
    );
    if (map.containsKey('description')) {
      result.description = wire.fieldOrNull(map, 'description', wire.string);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_description case final assigned?) 'description': assigned.value,
    'is_private': ?is_private,
    'name': ?name,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryUpdateParams &&
          other._description == _description &&
          other.is_private == is_private &&
          other.name == name);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([_description, is_private, name]);
}
