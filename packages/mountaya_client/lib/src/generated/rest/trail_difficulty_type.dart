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

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Trail difficulty as tagged in OpenStreetMap. Walking activities are graded
/// on the SAC hiking scale (sac_scale) and cycling activities on the
/// mountain-biking scale (mtb:scale); a stretch carries a value from whichever
/// scale matches the activity, and the value names its own scale. Most ways
/// carry no difficulty tag at all, so `unknown` is the common value and means
/// "not classified", not "easy". On the SAC hiking scale a way tagged below
/// `hiking` is reported as `unknown` too, because the routing engine does not
/// tell it apart from an untagged one.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const TrailDifficultyType(core.String value)
    implements core.String {
  /// No difficulty tag on this stretch. The most common value; it carries no
  /// difficulty claim.
  static const TrailDifficultyType unknown = TrailDifficultyType('unknown');

  /// Hiking. Trail is well cleared; flat or slightly sloped, no fall hazard.
  static const TrailDifficultyType hiking = TrailDifficultyType('hiking');

  /// Mountain hiking. Trail is continuous, may have exposed sections;
  /// sure-footedness required.
  static const TrailDifficultyType mountainHiking = TrailDifficultyType(
    'mountain-hiking',
  );

  /// Demanding mountain hiking. Partly exposed with fall hazard; hands
  /// occasionally needed; sure-footedness, good boots and alpine experience
  /// required.
  static const TrailDifficultyType demandingMountainHiking =
      TrailDifficultyType('demanding-mountain-hiking');

  /// Alpine hiking. Often pathless with exposed scrambling; familiarity with
  /// exposed terrain and an ice axe may be required.
  static const TrailDifficultyType alpineHiking = TrailDifficultyType(
    'alpine-hiking',
  );

  /// Demanding alpine hiking. Frequent scrambling with climbing up to UIAA
  /// grade II; high alpine experience required.
  static const TrailDifficultyType demandingAlpineHiking = TrailDifficultyType(
    'demanding-alpine-hiking',
  );

  /// Difficult alpine hiking. Sustained exposed scrambling and climbing;
  /// mountaineering equipment and experience required.
  static const TrailDifficultyType difficultAlpineHiking = TrailDifficultyType(
    'difficult-alpine-hiking',
  );

  /// mtb:scale=0. Solid surface, mostly gravel or packed dirt; no significant
  /// obstacles.
  static const TrailDifficultyType mtb0 = TrailDifficultyType('mtb-0');

  /// mtb:scale=1. Mostly solid with loose sections and small obstacles such as
  /// roots or stones.
  static const TrailDifficultyType mtb1 = TrailDifficultyType('mtb-1');

  /// mtb:scale=2. Loose surface with larger roots and stones; occasional
  /// dismounting expected.
  static const TrailDifficultyType mtb2 = TrailDifficultyType('mtb-2');

  /// mtb:scale=3. Slippery ground with large obstacles and switchbacks;
  /// advanced technique required.
  static const TrailDifficultyType mtb3 = TrailDifficultyType('mtb-3');

  /// mtb:scale=4. Loose scree, large boulders and tight switchbacks; expert
  /// technique required.
  static const TrailDifficultyType mtb4 = TrailDifficultyType('mtb-4');

  /// mtb:scale=5. Very steep and blocked with boulders and scree; extreme
  /// technique required.
  static const TrailDifficultyType mtb5 = TrailDifficultyType('mtb-5');

  /// mtb:scale=6. Barely rideable; sustained extreme obstacles and exposure.
  static const TrailDifficultyType mtb6 = TrailDifficultyType('mtb-6');

  /// Reads a `TrailDifficultyType` from its wire value, which may be one this
  /// build has never seen.
  static TrailDifficultyType fromJson(core.Object? json) =>
      TrailDifficultyType(wire.string(json));
}
