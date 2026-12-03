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

/// The surface a session token is minted for. It is fixed when the token is
/// minted and signed into it, so a token minted for one surface is never read
/// as one minted for another. It decides where the token is accepted and, on
/// the Data API and the Tile API, the usage surface every request it carries is
/// recorded under, which is what decides whether that request counts toward the
/// organization's limits, allowances and invoice. It does not decide what a
/// token minted without `user_id` reads: on every surface but `mcp`, such a
/// token reads what the publishable key alone does, the last published snapshot
/// and never a draft, and public-only listings.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SessionSurface(core.String value) implements core.String {
  /// Your own clients, and the surface a token minted without `surface` is.
  /// Accepted wherever a session token is but on the `studio-embedded`
  /// operations, which refuse it with a `401`. One minted without `user_id`
  /// reads what the publishable key alone does, and makes the `management`
  /// reads asked for no member role when its key carries `management`, so such
  /// a token minted for a key carrying `management` stays on your own backend;
  /// a token you hand to a page is minted for a key without `management`, and a
  /// backend that must read drafts mints for a member. What it reaches on the
  /// Data API and the Tile API is `api` usage, counted toward the
  /// organization's per-minute limits, its monthly allowances and its invoice.
  static const SessionSurface api = SessionSurface('api');

  /// Mountaya's MCP server, which mints its own tokens for the requests it
  /// makes on a caller's behalf. No other caller can ask for it, and neither
  /// REST surface accepts it. It is the one token that reads the organization's
  /// drafts on the Data API when minted without `user_id`. What it reaches on
  /// the Data API is `mcp` usage, counted as `api` usage is.
  static const SessionSurface mcp = SessionSurface('mcp');

  /// An Embedded Studio, the editor or its read-only viewer, mounted in your
  /// own product. Minted only for a publishable key that reaches the
  /// `studio-embedded` scope, of an organization that holds Embedded Studio,
  /// naming a member for the editor or minted without `user_id` for a viewer.
  /// It is the only token a `studio-embedded` operation accepts, and it is
  /// accepted wherever a session token is, the Map Studio API's `publishing`
  /// reads included. One minted without `user_id`, a viewer's, reads what the
  /// publishable key alone does, as every token minted without `user_id` but an
  /// `mcp` one does: the last published snapshot and never a draft, public-only
  /// listings, tiles cut from published content, and the Data API's `search`,
  /// `itinerary` and `exportItinerary` answered as the key alone. Unlike one
  /// minted for `api`, it makes no `management` read, which answers it the
  /// `401` a key alone gets. What it reaches on the Data API and the Tile API
  /// is `studio-embedded` usage, recorded and never counted toward the
  /// organization's limits, allowances or invoice, held instead to the bounds
  /// each API states for it. That holds while the organization holds Embedded
  /// Studio: while it does not, what the token reaches there is recorded and
  /// counted as `api` usage.
  static const SessionSurface studioEmbedded = SessionSurface(
    'studio-embedded',
  );

  /// Reads a `SessionSurface` from its wire value, which may be one this build
  /// has never seen.
  static SessionSurface fromJson(core.Object? json) =>
      SessionSurface(wire.string(json));
}
