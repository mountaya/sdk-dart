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

/// Parameters for updating a collection's editable fields. Every field is
/// optional: this is a patch, so an omitted field keeps its current value
/// rather than being cleared. Send `null`, or a description that trims to
/// nothing, to clear it; a collection always carries a name, so a name cannot
/// be cleared.
final class CollectionUpdateParams {
  /// Creates a `CollectionUpdateParams` from the properties it is given.
  ///
  /// `description` is a setter, assigned in a cascade after the type is built.
  CollectionUpdateParams({this.is_private, this.name});

  /// Free-text description of the collection, at most 100 characters as sent,
  /// stored with leading and trailing whitespace trimmed. Omit to keep the
  /// current value; `null`, or a value that trims to nothing, clears it.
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

  /// Whether the collection is private. A private collection is reached only
  /// with the key of the organization that owns it, so a private personal
  /// collection, owned by no organization, is reached by no key. A public
  /// collection is readable by id, read-only, with any publishable key that
  /// knows its identifier, and it is listed only in its own organization's
  /// listings. A share token reaches only what its link names, and reaches the
  /// collection it names whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization. Omit to keep the current
  /// value.
  final core.bool? is_private;

  /// Display name of the collection. Omit to keep the current value. At most 30
  /// characters as sent, and at least 2 once leading and trailing whitespace is
  /// trimmed; refused with a `409` when another collection in the organization
  /// already carries it. Names are compared exactly after trimming, case
  /// included, so `Alps` and `alps` are two different names. Sending its
  /// current name again is not a conflict. A name is one line: a tab, a line
  /// break or a line separator between two of its characters is a `400`, and
  /// one at either end is trimmed with the whitespace there.
  final core.String? name;

  /// Reads a `CollectionUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = CollectionUpdateParams(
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
      (other is CollectionUpdateParams &&
          other._description == _description &&
          other.is_private == is_private &&
          other.name == name);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([_description, is_private, name]);
}
