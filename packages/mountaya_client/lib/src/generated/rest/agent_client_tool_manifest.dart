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

/// Schema of a single browser-executed client tool the agent run may call. The
/// browser sends one manifest entry per contextual tool it can run on behalf of
/// the run; they are merged with the server tools into the schema list handed
/// to the model. A client tool may not shadow a server tool.
final class AgentClientToolManifest {
  /// Creates an `AgentClientToolManifest` from the properties it is given.
  const AgentClientToolManifest({
    required this.name,
    required this.description,
    required this.parameters,
    this.read_only,
    this.confirms,
  });

  /// Stable namespaced name of the client tool, for example
  /// `studio.collection.addItinerary`: dot-separated segments of letters,
  /// digits and hyphens, at most 64 characters, and unique within the manifest.
  /// It is not a display name: it is an identifier the model calls and the
  /// browser dispatches on, so the 2 to 30 characters that bound every name a
  /// person reads do not apply to it. A name outside this form, or one
  /// appearing twice, is a 400.
  final core.String name;

  /// Natural-language description of the tool, fed to the model's tool
  /// selection. Read by a model rather than shown to a person, so the
  /// 100-character ceiling that bounds every description a person reads does
  /// not apply to it; it holds at most 2000 characters.
  final core.String description;

  /// JSON Schema object describing the tool's arguments. It is forwarded to the
  /// model as sent, except where the organization's AI provider accepts only a
  /// plain object schema: there a top-level `anyOf`, `oneOf` or `allOf` is
  /// flattened into one object, `"type": "object"` is added where it is
  /// missing, and a value that is not an object becomes an empty object schema.
  /// The browser still validates every call against its own schema. At most 32
  /// top-level fields and 16 KiB as sent.
  final core.Map<core.String, core.Object?> parameters;

  /// Whether calling the tool only reads state and changes nothing. The run
  /// uses this to compact its transcript: a superseded read is dropped, while
  /// anything that may have changed the world is retained verbatim. Omitted
  /// when unknown, which the run treats as "may mutate" and never drops.
  final core.bool? read_only;

  /// Whether running the tool interrupts the user with a confirmation prompt
  /// before it takes effect. It is restated in the tool description the model
  /// is given, so the model can sequence an interrupting tool last rather than
  /// stalling a multi-step sequence midway. Omitted when false.
  final core.bool? confirms;

  /// Reads an `AgentClientToolManifest` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AgentClientToolManifest fromJson(core.Object? json) {
    final map = wire.object(json);
    return AgentClientToolManifest(
      name: wire.field(map, 'name', wire.string),
      description: wire.field(map, 'description', wire.string),
      parameters: wire.field(map, 'parameters', wire.mapOf(wire.any)),
      read_only: wire.fieldOrNull(map, 'read_only', wire.boolean),
      confirms: wire.fieldOrNull(map, 'confirms', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'description': description,
    'parameters': parameters,
    'read_only': ?read_only,
    'confirms': ?confirms,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AgentClientToolManifest &&
          other.name == name &&
          other.description == description &&
          wire.same(other.parameters, parameters) &&
          other.read_only == read_only &&
          other.confirms == confirms);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    name,
    description,
    wire.hashOf(parameters),
    read_only,
    confirms,
  ]);
}
