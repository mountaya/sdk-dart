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
import 'language.dart';
import 'terrain_variant.dart';
import 'theme.dart';
import 'unit_length.dart';
import 'unit_pace.dart';
import 'unit_slope.dart';
import 'unit_temperature.dart';

/// The organization's starting configuration for Map Publishing: which controls
/// and panels a visitor of an embed sees, and which units, theme and language
/// they see them in. These are *proposals*, not limits. Resolution runs URL
/// query parameter, then this object, then the Mountaya default, so most fields
/// here can be overridden per embed by the same-named query parameter
/// (`with_directions_control=false`, `terrain=...`, and so on). Two have no
/// same-named embed parameter: `with_collection_itineraries` and
/// `with_collection_zones`, which decide what a collection embed draws. They
/// are the defaults the Tile API's collection tile falls back to, and a tile
/// request overrides them with its own `with_itineraries` and `with_zones`
/// query parameters.
///
/// What a visitor cannot do is exceed `EmbeddedStudioSafetyRules`. Where both
/// objects carry the same key, the rule caps the default: a rule set to `false`
/// forces the matching default off for embeds regardless of what is set here.
/// Everything in this object but those two collection defaults is applied by
/// the client, which is why capability decisions that must hold against a
/// hostile caller live in the safety rules instead.
final class EmbeddedStudioDefaultProps {
  /// Creates an `EmbeddedStudioDefaultProps` from the properties it is given.
  const EmbeddedStudioDefaultProps({
    required this.preferred_language,
    required this.preferred_theme,
    required this.preferred_unit_length,
    required this.preferred_unit_pace,
    required this.preferred_unit_slope,
    required this.preferred_unit_temperature,
    required this.segments_color,
    required this.terrain,
    required this.terrain_variant,
    required this.with_access_restrictions,
    required this.with_collection_itineraries,
    required this.with_collection_zones,
    required this.with_directions_control,
    required this.with_download_control,
    required this.with_navigation_control,
    required this.with_overlays,
    required this.with_overlays_control,
    required this.with_preferences_control,
    required this.with_profile_analysis,
    required this.with_profile_characteristics,
    required this.with_profile_elevation,
    required this.with_profile_pace_control,
    required this.with_streetview_control,
    required this.with_terrains,
  });

  /// Language an embed's interface and place names start in.
  final Language preferred_language;

  /// Color theme an embed starts in. `auto` follows the visitor's
  /// operating-system preference.
  final Theme preferred_theme;

  /// Unit distances and elevations are displayed in.
  final UnitLength preferred_unit_length;

  /// Form travel rates are expressed in. `per-time` renders a speed (km/h with
  /// metric, mph with imperial); `per-distance` renders a pace, the reciprocal
  /// (min/km with metric, min/mi with imperial). The unit *system* still comes
  /// from `preferred_unit_length`; this chooses only the form.
  final UnitPace preferred_unit_pace;

  /// Unit gradients are displayed in, on both the elevation profile and the
  /// segment readouts.
  final UnitSlope preferred_unit_slope;

  /// Unit temperatures are displayed in.
  final UnitTemperature preferred_unit_temperature;

  /// Single color every itinerary segment is painted in on an embed, on both
  /// the map lines and the elevation profile bands. An empty string means each
  /// segment keeps its own color. Applies to an embed only, never to a shared
  /// itinerary view.
  ///
  /// A hex code with a leading hash, in three-digit or six-digit form; a
  /// three-digit value is stored expanded to six digits and lowercased, so
  /// `#F00` is accepted and read back as `#ff0000`. The empty string is the
  /// only other accepted value. Anything else is a 400.
  final core.String segments_color;

  /// Slug of the terrain an embed loads first, drawn from the terrain catalog
  /// the tiles API's layers manifest publishes. Only the initial selection: a
  /// visitor may switch to any terrain `with_terrains` permits. A slug absent
  /// from the manifest leaves the map on the Mountaya default terrain.
  final core.String terrain;

  /// Visual style the terrain starts in, for terrains that publish both a light
  /// and a dark rendering.
  final TerrainVariant terrain_variant;

  /// Whether the stretches of an itinerary's route whose access is restricted
  /// are drawn, as stripes and a warning icon per kind, read from the
  /// `itinerary_restrictions` layer of the itinerary tiles. No safety rule
  /// governs it.
  final core.bool with_access_restrictions;

  /// Whether a collection embed draws the itineraries the collection contains.
  /// It is the default a collection tile request without `with_itineraries`
  /// falls back to. Capped by `safety_rules.with_collection_itineraries`, which
  /// withholds the layer server-side when false.
  final core.bool with_collection_itineraries;

  /// Whether a collection embed draws the zones the collection contains, which
  /// are its published public zones, each as last published, since the embed
  /// reads as the public does. It is the default a collection tile request
  /// without `with_zones` falls back to. Capped by
  /// `safety_rules.with_collection_zones`, which withholds the layer
  /// server-side when false.
  final core.bool with_collection_zones;

  /// Whether the directions control is offered, opening the turn-by-turn
  /// directions of the itinerary's routed segments as they were stored, to
  /// read, print or download as a PDF. It computes no route: a visitor never
  /// routes between points of their own. No safety rule governs it.
  final core.bool with_directions_control;

  /// Whether the export control is offered, letting a visitor download an
  /// itinerary in any of the export formats (GPX, FIT, TCX, GeoJSON, KML, KMZ
  /// and CSV). No safety rule governs it.
  final core.bool with_download_control;

  /// Whether the map navigation controls, the zoom and compass buttons, are
  /// shown. An embed never offers geolocation, whatever this says, because it
  /// never asks a visitor for their location. No safety rule governs it; the
  /// zoom range a visitor can actually reach is set by `safety_rules.zoom_min`
  /// and `safety_rules.zoom_max`.
  final core.bool with_navigation_control;

  /// Slugs of the terrain overlays offered in the overlay picker. **An empty
  /// array, or one holding the entry `"*"` anywhere, offers the whole
  /// catalog**; any other list narrows the picker to those slugs and drops a
  /// category left with nothing to show. Note that this is a display list only
  /// and its empty case reads the OPPOSITE way from
  /// `safety_rules.with_overlays`, where an empty array denies every overlay.
  /// An overlay offered here but absent from the safety rule renders no tiles.
  final core.List<core.String> with_overlays;

  /// Whether the overlay time cursor is offered, letting a visitor move an
  /// overlay backwards or forwards in time. Capped by
  /// `safety_rules.with_overlays_control`, which, when false, refuses a tile
  /// asked for more than 15 minutes from the current instant on every overlay
  /// the server draws per instant.
  ///
  /// It governs the time cursor alone. It neither offers nor hides the layers
  /// control: which overlays a visitor may switch on and off is
  /// `with_overlays`, capped by `safety_rules.with_overlays`, and which
  /// terrains the switcher offers is `with_terrains`, so an embed whose
  /// overlays are drawn only at the present instant still offers every overlay
  /// its cap admits.
  final core.bool with_overlays_control;

  /// Whether the preferences control is offered, letting a visitor change the
  /// units (distance, travel rate, slope and temperature) and the interface
  /// language for their visit. The theme is not among them: an embed keeps the
  /// publisher's `preferred_theme`. No safety rule governs it; it never
  /// persists anything to the organization.
  final core.bool with_preferences_control;

  /// Whether the profile's computed terrain analysis is shown: the surface and
  /// way-type bars under the elevation chart, and the surface, way type, trail
  /// difficulty, slope and aspect readings of its hover readout. Capped by
  /// `safety_rules.with_profile_analysis`, which strips the analysis from the
  /// payload server-side when false, so turning this on against a false rule
  /// shows nothing.
  ///
  /// Read AGAINST `with_profile_elevation`: on a pointer device the bars are
  /// revealed by hovering the elevation curve and are aligned to its distance
  /// axis, so the analysis shows nothing while the chart is off.
  final core.bool with_profile_analysis;

  /// Whether the itinerary's summary characteristics (distance, ascent,
  /// descent, duration) are shown alongside the profile. No safety rule governs
  /// it.
  final core.bool with_profile_characteristics;

  /// Whether the elevation profile chart is shown. Capped by
  /// `safety_rules.with_profile_elevation`, which forces the control off and
  /// disables it when false.
  final core.bool with_profile_elevation;

  /// Whether the pace control is offered on the elevation profile, letting a
  /// visitor enter their own travel rate and read the itinerary re-timed for
  /// it. Resolution runs URL query parameter, then this object, then the
  /// Mountaya default, like the rest of this object. The override is
  /// session-local and persists nothing: the itinerary's committed speeds are
  /// untouched, every other visitor reads the author's figures, and clearing
  /// the field restores them. No safety rule governs it; the re-time reveals
  /// nothing a visitor cannot already read.
  ///
  /// Requires BOTH `with_profile_elevation` and `with_profile_characteristics`,
  /// for two different reasons. The chart, because the rate is read against the
  /// curve it re-times. The characteristics row, because that row is WHERE the
  /// field renders, beside the segment chooser. With either of them off the
  /// field is withheld however the embed is configured.
  final core.bool with_profile_pace_control;

  /// Whether the street-level imagery control is offered. No safety rule
  /// governs it.
  final core.bool with_streetview_control;

  /// Slugs of the terrains offered in the terrain switcher. **An empty array,
  /// or one holding the entry `"*"` anywhere, offers every terrain in the
  /// manifest**; any other list narrows the switcher to those slugs. This is
  /// the one allowlist with no safety rule behind it. Enforcement is
  /// client-side only, which is why it sits here rather than on
  /// `EmbeddedStudioSafetyRules`: terrain tiles carry no organization-private
  /// data, so restricting the switcher is a presentation choice, not a security
  /// boundary. Treat it accordingly.
  final core.List<core.String> with_terrains;

  /// Reads an `EmbeddedStudioDefaultProps` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static EmbeddedStudioDefaultProps fromJson(core.Object? json) {
    final map = wire.object(json);
    return EmbeddedStudioDefaultProps(
      preferred_language: wire.field(
        map,
        'preferred_language',
        Language.fromJson,
      ),
      preferred_theme: wire.field(map, 'preferred_theme', Theme.fromJson),
      preferred_unit_length: wire.field(
        map,
        'preferred_unit_length',
        UnitLength.fromJson,
      ),
      preferred_unit_pace: wire.field(
        map,
        'preferred_unit_pace',
        UnitPace.fromJson,
      ),
      preferred_unit_slope: wire.field(
        map,
        'preferred_unit_slope',
        UnitSlope.fromJson,
      ),
      preferred_unit_temperature: wire.field(
        map,
        'preferred_unit_temperature',
        UnitTemperature.fromJson,
      ),
      segments_color: wire.field(map, 'segments_color', wire.string),
      terrain: wire.field(map, 'terrain', wire.string),
      terrain_variant: wire.field(
        map,
        'terrain_variant',
        TerrainVariant.fromJson,
      ),
      with_access_restrictions: wire.field(
        map,
        'with_access_restrictions',
        wire.boolean,
      ),
      with_collection_itineraries: wire.field(
        map,
        'with_collection_itineraries',
        wire.boolean,
      ),
      with_collection_zones: wire.field(
        map,
        'with_collection_zones',
        wire.boolean,
      ),
      with_directions_control: wire.field(
        map,
        'with_directions_control',
        wire.boolean,
      ),
      with_download_control: wire.field(
        map,
        'with_download_control',
        wire.boolean,
      ),
      with_navigation_control: wire.field(
        map,
        'with_navigation_control',
        wire.boolean,
      ),
      with_overlays: wire.field(map, 'with_overlays', wire.listOf(wire.string)),
      with_overlays_control: wire.field(
        map,
        'with_overlays_control',
        wire.boolean,
      ),
      with_preferences_control: wire.field(
        map,
        'with_preferences_control',
        wire.boolean,
      ),
      with_profile_analysis: wire.field(
        map,
        'with_profile_analysis',
        wire.boolean,
      ),
      with_profile_characteristics: wire.field(
        map,
        'with_profile_characteristics',
        wire.boolean,
      ),
      with_profile_elevation: wire.field(
        map,
        'with_profile_elevation',
        wire.boolean,
      ),
      with_profile_pace_control: wire.field(
        map,
        'with_profile_pace_control',
        wire.boolean,
      ),
      with_streetview_control: wire.field(
        map,
        'with_streetview_control',
        wire.boolean,
      ),
      with_terrains: wire.field(map, 'with_terrains', wire.listOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'preferred_language': preferred_language,
    'preferred_theme': preferred_theme,
    'preferred_unit_length': preferred_unit_length,
    'preferred_unit_pace': preferred_unit_pace,
    'preferred_unit_slope': preferred_unit_slope,
    'preferred_unit_temperature': preferred_unit_temperature,
    'segments_color': segments_color,
    'terrain': terrain,
    'terrain_variant': terrain_variant,
    'with_access_restrictions': with_access_restrictions,
    'with_collection_itineraries': with_collection_itineraries,
    'with_collection_zones': with_collection_zones,
    'with_directions_control': with_directions_control,
    'with_download_control': with_download_control,
    'with_navigation_control': with_navigation_control,
    'with_overlays': with_overlays,
    'with_overlays_control': with_overlays_control,
    'with_preferences_control': with_preferences_control,
    'with_profile_analysis': with_profile_analysis,
    'with_profile_characteristics': with_profile_characteristics,
    'with_profile_elevation': with_profile_elevation,
    'with_profile_pace_control': with_profile_pace_control,
    'with_streetview_control': with_streetview_control,
    'with_terrains': with_terrains,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is EmbeddedStudioDefaultProps &&
          other.preferred_language == preferred_language &&
          other.preferred_theme == preferred_theme &&
          other.preferred_unit_length == preferred_unit_length &&
          other.preferred_unit_pace == preferred_unit_pace &&
          other.preferred_unit_slope == preferred_unit_slope &&
          other.preferred_unit_temperature == preferred_unit_temperature &&
          other.segments_color == segments_color &&
          other.terrain == terrain &&
          other.terrain_variant == terrain_variant &&
          other.with_access_restrictions == with_access_restrictions &&
          other.with_collection_itineraries == with_collection_itineraries &&
          other.with_collection_zones == with_collection_zones &&
          other.with_directions_control == with_directions_control &&
          other.with_download_control == with_download_control &&
          other.with_navigation_control == with_navigation_control &&
          wire.same(other.with_overlays, with_overlays) &&
          other.with_overlays_control == with_overlays_control &&
          other.with_preferences_control == with_preferences_control &&
          other.with_profile_analysis == with_profile_analysis &&
          other.with_profile_characteristics == with_profile_characteristics &&
          other.with_profile_elevation == with_profile_elevation &&
          other.with_profile_pace_control == with_profile_pace_control &&
          other.with_streetview_control == with_streetview_control &&
          wire.same(other.with_terrains, with_terrains));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    preferred_language,
    preferred_theme,
    preferred_unit_length,
    preferred_unit_pace,
    preferred_unit_slope,
    preferred_unit_temperature,
    segments_color,
    terrain,
    terrain_variant,
    with_access_restrictions,
    with_collection_itineraries,
    with_collection_zones,
    with_directions_control,
    with_download_control,
    with_navigation_control,
    wire.hashOf(with_overlays),
    with_overlays_control,
    with_preferences_control,
    with_profile_analysis,
    with_profile_characteristics,
    with_profile_elevation,
    with_profile_pace_control,
    with_streetview_control,
    wire.hashOf(with_terrains),
  ]);
}
