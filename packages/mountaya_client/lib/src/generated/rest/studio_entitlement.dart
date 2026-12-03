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

/// A feature of Map Studio a person may use in one organization, as
/// `getMyOrganizations` answers it on each membership in `studio_entitlements`.
/// Each names a feature rather than a tier, so an agreement that covers some
/// features and leaves others out is stated exactly, and a studio reads these
/// from its host's viewer rather than deciding them from the products an
/// organization holds.
///
/// They follow from what the organization holds and from the member's role. A
/// member of an organization whose agreement includes Map Studio holds every
/// one of them but six: `copilot`, which a `viewer` does not hold, `embed`,
/// `publish`, `video-export` and `video-organization-modes`, which take Map
/// Publishing as well, since each is part of publishing a map, and
/// `white-label`, which takes White label as well. A member of an organization
/// without Map Studio holds `map-pois` alone. Under a publishable key,
/// `map-overlays`, `map-pois` and `profile-insights` also follow the
/// organization's safety rules, as `studio_entitlements` on a membership says.
///
/// They show or withhold what a studio offers and authorize nothing: every
/// request is still refused by its own rule, so an answer read before a change
/// of agreement only offers or withholds a feature until the next read.
///
/// A member is kebab-case, as every enum member on this surface is: the surface
/// and the feature joined by a hyphen where the feature belongs to a surface,
/// and the feature alone where it is the surface.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const StudioEntitlement(core.String value)
    implements core.String {
  /// The link to a place's external page in the map's context menu.
  static const StudioEntitlement contextMenuInsights = StudioEntitlement(
    'context-menu-insights',
  );

  /// The co-pilot, with its conversations and its runs. A run also needs the
  /// organization's AI provider configuration, which the run itself answers
  /// for.
  static const StudioEntitlement copilot = StudioEntitlement('copilot');

  /// Embedding an itinerary or a collection in another site, through Mountaya's
  /// hosted embed, which needs Map Publishing.
  static const StudioEntitlement embed = StudioEntitlement('embed');

  /// The overlays and enrichments drawn over the base map, the points of
  /// interest aside, with the timestamp scrubber that steps through them.
  static const StudioEntitlement mapOverlays = StudioEntitlement(
    'map-overlays',
  );

  /// The points of interest, their groups and their overlay menu, and a
  /// waypoint picked from one of them.
  static const StudioEntitlement mapPois = StudioEntitlement('map-pois');

  /// The enrichment bands of the elevation profile.
  static const StudioEntitlement profileInsights = StudioEntitlement(
    'profile-insights',
  );

  /// Publishing an itinerary or a zone, downloading an itinerary's draft as a
  /// file, and the ways into an embed, each of which needs Map Publishing. A
  /// studio offers none of them without it rather than offer what is refused
  /// with a `402`. It is held whatever the member's role, and publishing also
  /// asks for a role that writes, which `postItineraryPublication` and
  /// `postZonePublication` check.
  static const StudioEntitlement publish = StudioEntitlement('publish');

  /// Exporting an itinerary as a video, which needs Map Publishing.
  static const StudioEntitlement videoExport = StudioEntitlement(
    'video-export',
  );

  /// The modes and presets of a video export beyond the plain one, which needs
  /// Map Publishing as `video-export` does.
  static const StudioEntitlement videoOrganizationModes = StudioEntitlement(
    'video-organization-modes',
  );

  /// The Mountaya mark comes off the video preview and the frames of an
  /// exported video. Tile attribution is a licence obligation and stays on
  /// every map.
  static const StudioEntitlement whiteLabel = StudioEntitlement('white-label');

  /// Reads a `StudioEntitlement` from its wire value, which may be one this
  /// build has never seen.
  static StudioEntitlement fromJson(core.Object? json) =>
      StudioEntitlement(wire.string(json));
}
