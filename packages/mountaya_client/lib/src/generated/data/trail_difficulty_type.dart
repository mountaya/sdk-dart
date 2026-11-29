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

/// Trail difficulty as tagged in OpenStreetMap. Walking activities are graded
/// on the SAC hiking scale (`sac_scale`) and cycling activities on the
/// mountain-biking scale (`mtb:scale`); a stretch carries a value from
/// whichever scale matches the activity, and the value names its own scale.
///
/// Most ways carry no difficulty tag at all, so UNKNOWN is the common value and
/// means "not classified", not "easy". On the SAC hiking scale a way tagged
/// below HIKING is reported as UNKNOWN too, because the routing engine does not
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
  static const TrailDifficultyType unknown = TrailDifficultyType('UNKNOWN');

  /// Hiking. Trail is well cleared; flat or slightly sloped, no fall hazard.
  static const TrailDifficultyType hiking = TrailDifficultyType('HIKING');

  /// Mountain hiking. Trail is continuous, may have exposed sections;
  /// sure-footedness required.
  static const TrailDifficultyType mountainHiking = TrailDifficultyType(
    'MOUNTAIN_HIKING',
  );

  /// Demanding mountain hiking. Partly exposed with fall hazard; hands
  /// occasionally needed; sure-footedness, good boots and alpine experience
  /// required.
  static const TrailDifficultyType demandingMountainHiking =
      TrailDifficultyType('DEMANDING_MOUNTAIN_HIKING');

  /// Alpine hiking. Often pathless with exposed scrambling; familiarity with
  /// exposed terrain and an ice axe may be required.
  static const TrailDifficultyType alpineHiking = TrailDifficultyType(
    'ALPINE_HIKING',
  );

  /// Demanding alpine hiking. Frequent scrambling with climbing up to UIAA
  /// grade II; high alpine experience required.
  static const TrailDifficultyType demandingAlpineHiking = TrailDifficultyType(
    'DEMANDING_ALPINE_HIKING',
  );

  /// Difficult alpine hiking. Sustained exposed scrambling and climbing;
  /// mountaineering equipment and experience required.
  static const TrailDifficultyType difficultAlpineHiking = TrailDifficultyType(
    'DIFFICULT_ALPINE_HIKING',
  );

  /// mtb:scale=0. Solid surface, mostly gravel or packed dirt; no significant
  /// obstacles.
  static const TrailDifficultyType mtb0 = TrailDifficultyType('MTB_0');

  /// mtb:scale=1. Mostly solid with loose sections and small obstacles such as
  /// roots or stones.
  static const TrailDifficultyType mtb1 = TrailDifficultyType('MTB_1');

  /// mtb:scale=2. Loose surface with larger roots and stones; occasional
  /// dismounting expected.
  static const TrailDifficultyType mtb2 = TrailDifficultyType('MTB_2');

  /// mtb:scale=3. Slippery ground with large obstacles and switchbacks;
  /// advanced technique required.
  static const TrailDifficultyType mtb3 = TrailDifficultyType('MTB_3');

  /// mtb:scale=4. Loose scree, large boulders and tight switchbacks; expert
  /// technique required.
  static const TrailDifficultyType mtb4 = TrailDifficultyType('MTB_4');

  /// mtb:scale=5. Very steep and blocked with boulders and scree; extreme
  /// technique required.
  static const TrailDifficultyType mtb5 = TrailDifficultyType('MTB_5');

  /// mtb:scale=6. Barely rideable; sustained extreme obstacles and exposure.
  static const TrailDifficultyType mtb6 = TrailDifficultyType('MTB_6');

  /// Reads a `TrailDifficultyType` from its wire value, which may be one this
  /// build has never seen.
  static TrailDifficultyType fromJson(core.Object? json) =>
      TrailDifficultyType(wire.string(json));
}
