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

/// Which surface a tile request arrived from. `api`, the organization's own
/// clients, and `embedding`, the Mountaya-hosted embed drawing under one of its
/// keys, count toward the Tile API's per-minute limit and its monthly
/// allowance, recorded apart so the organization sees each. The others are
/// Mountaya's own surfaces drawing for the organization: they are recorded so
/// the organization can see them and are never counted, held instead to the
/// bounds the Tile API states for each.
///
/// A tile drawn through a share link is `share`, whatever page asked for it.
/// Under a key, a tile drawn with a session token minted for the
/// `studio-embedded` surface is `studio-embedded` while the organization holds
/// Embedded Studio, and `api` while it does not; one drawn inside the
/// Mountaya-hosted embed is `embedding`, and anything else presenting the key
/// is `api`. A tile drawn by Map Studio in Mountaya's web application, for a
/// person signed in to it, is `studio-online`.
///
/// It is one of two vocabularies spelled `surface` on this contract, and the
/// one the caller does not choose: the server decides it from where the request
/// arrived. `ReadSurface`, the `?surface=` query parameter, names which
/// snapshot a read returns.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageTileSurface(core.String value)
    implements core.String {
  /// A direct Tile API call under one of the organization's keys. Counted.
  static const UsageTileSurface api = UsageTileSurface('api');

  /// A tile drawn by Map Studio in Mountaya's web application, recorded under
  /// the organization the studio had open when the person signed in to it is a
  /// member of it. Never counted.
  static const UsageTileSurface studioOnline = UsageTileSurface(
    'studio-online',
  );

  /// A tile drawn by an Embedded Studio, with a session token minted for the
  /// `studio-embedded` surface, while the organization holds Embedded Studio.
  /// Never counted.
  static const UsageTileSurface studioEmbedded = UsageTileSurface(
    'studio-embedded',
  );

  /// A tile drawn by the Mountaya-hosted embed under one of the organization's
  /// keys. Counted, as `api` is.
  static const UsageTileSurface embedding = UsageTileSurface('embedding');

  /// A tile drawn through a share link, recorded under the organization that
  /// owns the link. Never counted.
  static const UsageTileSurface share = UsageTileSurface('share');

  /// Reads a `UsageTileSurface` from its wire value, which may be one this
  /// build has never seen.
  static UsageTileSurface fromJson(core.Object? json) =>
      UsageTileSurface(wire.string(json));
}
