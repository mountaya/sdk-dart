import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show CameraPose, OrganizationRead, ZoomBounds;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import '../../edit/contracts/waypoint_edit.dart';
import 'map_layer.dart';
import 'map_marker.dart';
import 'map_readout.dart';
import 'map_source.dart';

/// MapLibre Native's own zoom floor, which the renderer draws on: it draws
/// nothing under 0.
const double nativeZoomFloor = 0;

/// MapLibre Native's own zoom ceiling, which the renderer draws on: it builds
/// a map with a ceiling of 25.5.
const double nativeZoomCeiling = 25.5;

/// What a map shows: its base map and the terrain it is, its camera and the
/// limits it is held to, the language its labels speak, what it draws above
/// the base map, the sources and the layers in the order they draw, the
/// markers it shows above them, the waypoint being placed on it, whether a
/// refusal of access stands, where the read of its organization stands and
/// what it answered, the instant its time-aware overlays are drawn for, and the
/// readout open on it.
///
/// It is the state `MapEngine` holds and the renderer draws, so a consumer
/// who draws a map of their own reads the same state. Two are equal where
/// they show the same, each part compared as every Geo value compares.
@immutable
final class MapState {
  /// A map showing the parts given.
  MapState({
    required this.style,
    required this.camera,
    required this.labelLanguage,
    List<MapSource> sources = const [],
    List<MapLayer> layers = const [],
    List<MapMarker> markers = const [],
    this.maxBounds,
    this.zoomBounds = const ZoomBounds(
      minZoom: nativeZoomFloor,
      maxZoom: nativeZoomCeiling,
    ),
    List<List<List<double>>> activeSegments = const [],
    this.waypointEdit,
    this.isAccessRequired = false,
    this.terrain,
    this.terrainVariant = tile_schema.TerrainVariant.light,
    this.organizationRead = OrganizationRead.waiting,
    this.organization,
    this.instant,
    this.readout,
  }) : sources = List.unmodifiable(sources),
       layers = List.unmodifiable(layers),
       markers = List.unmodifiable(markers),
       activeSegments = List.unmodifiable(activeSegments);

  /// A map showing the parts given, each list one a state already holds, or
  /// one made unmodifiable for it, kept as the very list: a state that
  /// changes its camera holds the layers the state before it held, the same
  /// list, so a renderer that drew them knows them by identity alone.
  const MapState._parts({
    required this.style,
    required this.camera,
    required this.labelLanguage,
    required this.sources,
    required this.layers,
    required this.markers,
    required this.maxBounds,
    required this.zoomBounds,
    required this.activeSegments,
    required this.waypointEdit,
    required this.isAccessRequired,
    required this.terrain,
    required this.terrainVariant,
    required this.organizationRead,
    required this.organization,
    required this.instant,
    required this.readout,
  });

  /// The base map's style document, which the renderer fetches for itself,
  /// or `null` before one is chosen, where nothing but what the map draws
  /// above it is shown.
  final Uri? style;

  /// Where the camera stands: its centre, its zoom, its pitch and its bearing.
  final CameraPose camera;

  /// The language the map's labels speak.
  final rest_schema.Language labelLanguage;

  /// Every source the map's layers read, in the order they were added.
  final List<MapSource> sources;

  /// Every layer the map draws above its base map, bottom to top, in the
  /// order the one layer registry ranks them.
  final List<MapLayer> layers;

  /// Every marker the map shows, above everything it draws, in the order they
  /// were added, the last one on top.
  final List<MapMarker> markers;

  /// The pan lock the camera is held within, `[west, south, east, north]` as
  /// the renderer is handed it, its east edge past 180 where it crosses the
  /// antimeridian, or `null` for none.
  final List<double>? maxBounds;

  /// The zoom window the camera is held to, the renderer's own where none is
  /// set: MapLibre Native's, from 0, under which it draws nothing, to 25.5
  /// (`map.camera.zoom-window`).
  final ZoomBounds zoomBounds;

  /// The lines an edit's magnet places a waypoint on, each a list of
  /// positions, none where the magnet is off (`map.edit.snap`).
  final List<List<List<double>>> activeSegments;

  /// The waypoint being placed, or `null` where none is.
  final WaypointEdit? waypointEdit;

  /// Whether a refusal of access stands: one of the map's own requests was
  /// refused a 401, a 402 or a 403, and the source it came from has loaded no
  /// tile since, or, for a refusal naming no source, no style has loaded since
  /// (`map.events.access-standing`).
  final bool isAccessRequired;

  /// The slug of the Tile API's terrain the base map is, as the catalogue
  /// spells it, or `null` for a style of the app's own, or none
  /// (`map.basemap.terrain`).
  final String? terrain;

  /// The variant the map draws the catalogue's terrains in: the drawn
  /// document's where the terrain's two variants are two documents, else the
  /// one the app asked for last, light until it asks for dark.
  final tile_schema.TerrainVariant terrainVariant;

  /// Where the read of the map's organization stands
  /// (`organizationWatermark`): waiting until it answers or fails,
  /// [OrganizationRead.timedOut] once one attempt's time budget has passed
  /// with no answer while it goes on, and [OrganizationRead.noKey] at once for
  /// a client holding no publishable key, which reads none.
  final OrganizationRead organizationRead;

  /// The organization the map's read answered (`map.organization.read`), or
  /// `null` before it answers and where it fails.
  ///
  /// Two states compare it by identity, the read shared by every map of its key
  /// answering one value.
  final rest_schema.Organization? organization;

  /// The instant the map's time-aware overlays are drawn for, as
  /// `MapEngine.setInstant` pinned it last, or `null` where none is pinned
  /// (`map.overlays.instant`).
  ///
  /// A readout open on the map states the moment it names beside its band, as
  /// Geo's `overlayInstant` reads it, so the moment follows each pin while the
  /// readout stands.
  final DateTime? instant;

  /// The readout a right-click or a long press opened, or `null` where none is
  /// open (`map.readout.open`).
  final MapReadout? readout;

  /// Returns this state with the parts given in place of its own, every other
  /// as it is, each list it keeps the very list it holds; a nullable part is
  /// replaced by `null` where it is given as `null`.
  @internal
  MapState copyWith({
    Object? style = _kept,
    CameraPose? camera,
    rest_schema.Language? labelLanguage,
    List<MapSource>? sources,
    List<MapLayer>? layers,
    List<MapMarker>? markers,
    Object? maxBounds = _kept,
    ZoomBounds? zoomBounds,
    List<List<List<double>>>? activeSegments,
    Object? waypointEdit = _kept,
    bool? isAccessRequired,
    Object? terrain = _kept,
    tile_schema.TerrainVariant? terrainVariant,
    OrganizationRead? organizationRead,
    Object? organization = _kept,
    Object? instant = _kept,
    Object? readout = _kept,
  }) => MapState._parts(
    style: identical(style, _kept) ? this.style : style as Uri?,
    camera: camera ?? this.camera,
    labelLanguage: labelLanguage ?? this.labelLanguage,
    sources: sources == null ? this.sources : List.unmodifiable(sources),
    layers: layers == null ? this.layers : List.unmodifiable(layers),
    markers: markers == null ? this.markers : List.unmodifiable(markers),
    maxBounds: identical(maxBounds, _kept)
        ? this.maxBounds
        : maxBounds as List<double>?,
    zoomBounds: zoomBounds ?? this.zoomBounds,
    activeSegments: activeSegments == null
        ? this.activeSegments
        : List.unmodifiable(activeSegments),
    waypointEdit: identical(waypointEdit, _kept)
        ? this.waypointEdit
        : waypointEdit as WaypointEdit?,
    isAccessRequired: isAccessRequired ?? this.isAccessRequired,
    terrain: identical(terrain, _kept) ? this.terrain : terrain as String?,
    terrainVariant: terrainVariant ?? this.terrainVariant,
    organizationRead: organizationRead ?? this.organizationRead,
    organization: identical(organization, _kept)
        ? this.organization
        : organization as rest_schema.Organization?,
    instant: identical(instant, _kept) ? this.instant : instant as DateTime?,
    readout: identical(readout, _kept) ? this.readout : readout as MapReadout?,
  );

  @override
  bool operator ==(Object other) =>
      other is MapState &&
      other.style == style &&
      other.camera == camera &&
      other.labelLanguage == labelLanguage &&
      _sameItems(other.sources, sources) &&
      _sameItems(other.layers, layers) &&
      _sameItems(other.markers, markers) &&
      geoEquals(other.maxBounds, maxBounds) &&
      other.zoomBounds == zoomBounds &&
      geoEquals(other.activeSegments, activeSegments) &&
      other.waypointEdit == waypointEdit &&
      other.isAccessRequired == isAccessRequired &&
      other.terrain == terrain &&
      other.terrainVariant == terrainVariant &&
      other.organizationRead == organizationRead &&
      identical(other.organization, organization) &&
      other.instant == instant &&
      other.readout == readout;

  @override
  int get hashCode => Object.hash(
    style,
    camera,
    labelLanguage,
    Object.hashAll(sources),
    Object.hashAll(layers),
    Object.hashAll(markers),
    geoHash(maxBounds),
    zoomBounds,
    geoHash(activeSegments),
    waypointEdit,
    isAccessRequired,
    terrain,
    terrainVariant,
    organizationRead,
    identityHashCode(organization),
    instant,
    readout,
  );

  @override
  String toString() =>
      'MapState(style: $style, camera: $camera, labelLanguage: '
      '$labelLanguage, sources: $sources, layers: $layers, markers: $markers, '
      'maxBounds: $maxBounds, zoomBounds: $zoomBounds, activeSegments: '
      '$activeSegments, waypointEdit: $waypointEdit, isAccessRequired: '
      '$isAccessRequired, terrain: $terrain, terrainVariant: $terrainVariant, '
      'organizationRead: $organizationRead, organization: $organization, '
      'instant: $instant, readout: $readout)';
}

/// What a part given as nothing to [MapState.copyWith] is, so it is kept.
const Object _kept = Object();

bool _sameItems(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index += 1) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
