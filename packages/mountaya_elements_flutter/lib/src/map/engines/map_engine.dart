import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
// ignore: implementation_imports
import 'package:mountaya_client/src/transport/engines/mountaya.dart'
    show ClientMapReads;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../edit/contracts/screen_projection.dart';
import '../../edit/contracts/waypoint_edit.dart';
import '../../edit/rules/snap_to_active_segments.dart';
import '../../seams/contracts/geolocation.dart';
import '../../seams/contracts/geolocation_fix.dart';
import '../../seams/contracts/geolocation_permission.dart';
import '../../seams/engines/device_language.dart';
import '../../seams/engines/inert_geolocation.dart';
import '../contracts/access_answer.dart';
import '../contracts/analysis_handle.dart';
import '../contracts/analysis_kind.dart';
import '../contracts/camera_fit.dart';
import '../contracts/camera_motion.dart';
import '../contracts/camera_target.dart';
import '../contracts/content_slot.dart';
import '../contracts/control_move.dart';
import '../contracts/credited_source.dart';
import '../contracts/cursor_marker_target.dart';
import '../contracts/geometry_slot.dart';
import '../contracts/held_analysis.dart';
import '../contracts/leg_emphasis_target.dart';
import '../contracts/map_content.dart';
import '../contracts/map_event.dart';
import '../contracts/map_exception.dart';
import '../contracts/map_layer.dart';
import '../contracts/map_marker.dart';
import '../contracts/map_patch.dart';
import '../contracts/map_readout.dart';
import '../contracts/map_exception_kind.dart';
import '../contracts/map_request_rule.dart';
import '../contracts/map_source.dart';
import '../contracts/map_state.dart';
import '../contracts/map_surface.dart';
import '../contracts/map_tap.dart';
import '../contracts/point_query.dart';
import '../contracts/queried_feature.dart';
import '../contracts/shown_map.dart';
import '../contracts/slot_geometry.dart';
import '../contracts/standing_refusals.dart';
import '../contracts/zoom_limit.dart';
import '../rules/access_refusal_status.dart';
import '../rules/access_standing_after.dart';
import '../rules/analysis_layers.dart';
import '../rules/base_map_of.dart';
import '../rules/control_move_target.dart';
import '../rules/geometry_slot_layers.dart';
import '../rules/layers_manifest_address.dart';
import '../rules/map_credits.dart';
import '../rules/query_layer_ids.dart';
import '../rules/read_camera_fit.dart';
import '../rules/read_camera_target.dart';
import '../rules/relabelled_base_labels.dart';
import '../rules/road_access_layers_of.dart';
import '../rules/search_highlight_layers.dart';
import '../rules/stated_members.dart';
import '../rules/terrain_variant_of_style.dart';
import '../rules/zoom_window_after.dart';
import 'map_layer_registry.dart';
import 'organization_reads.dart';
import 'slot_requests.dart';

/// A turn, in degrees: a pan lock at least this wide covers every longitude.
const double _degreesPerTurn = 360;

/// How far from a marker's point, in logical pixels, a tap is on it.
const double _markerRadius = 22;

/// A layout's `visibility` for a layer drawn.
const String _visible = 'visible';

/// A layout's `visibility` for a layer hidden.
const String _hidden = 'none';

/// How long a zoom control's step eases, the platform's motion and no
/// contract's.
const Duration _zoomEase = Duration(milliseconds: 250);

/// How long a reset of north eases, as MapLibre's own reset takes.
const Duration _northReset = Duration(seconds: 1);

/// What a map with no projection answers a projection with.
const List<double> _noPoint = [double.nan, double.nan];

/// The terrain sample's elevation, the one field a map's elevation reads.
const Map<String, Object?> _elevationAlone = {
  'samples': {'elevation': true},
};

/// The map's state and its machine, which the app owns: the base map, the
/// camera and the pan lock and zoom window it is held to, the language the
/// labels speak, every source and layer drawn above the base map, the
/// markers shown above them, the waypoint being placed, and whether a refusal
/// of access stands, which the renderer draws and a consumer who draws a map
/// of their own reads as [state].
///
/// It takes the app's `Mountaya`, never a client of its own: the map reads
/// the Tile API's catalogue and the content it draws by id through it, and
/// the renderer sends its own requests for tiles, styles, sprites and glyphs
/// with its credential, its language and the SDK that makes them
/// (`Mountaya.mapRequestHeaders`), beside the headers of the app's own
/// [requestRules]. A map given no label language labels in the client's, the
/// one it sends as `Accept-Language`, and in the device's where the client
/// names none.
///
/// ```dart
/// final map = MapEngine(mountaya);
/// await map.setTerrain();
/// await map.setItinerary(itineraryId, fit: const CameraFit());
/// await map.setZones(shown: true);
/// ```
///
/// It holds content in slots, each drawing its latest request
/// (`map.slots.latest-request`): the itinerary and the collection drawn by
/// id, the itineraries and zones switched on, the classic overlay and the
/// enrichments the catalogue names, a specification an app draws under a
/// name of its own, each Data API result drawn under its id, and the three
/// geometry slots. Every layer goes through the one layer registry, which
/// ranks it by the contract's layer order, keeps the caller's word on its
/// visibility by its id (`map.layers.visibility`), and is drawn again on every
/// base map a switch brings in (`map.basemap.replay`). A layer is changed by a
/// patch (`map.engine.patch`).
///
/// The camera moves by [jump], [ease] and [fly] (`map.camera.pose`), frames a
/// box by [fitBounds], steps by [zoomIn], [zoomOut] and [resetNorth]
/// (`map.camera.control-moves`), and locates the device by [locate]
/// (`map.camera.locate`). A point query asks only about the layers the map
/// placed (`map.query.layers`), answered at once by [featuresAt] and read
/// from the renderer at any point by [queryFeaturesAt], and what happens on
/// the map is told by [events].
///
/// It reads its organization once per publishable key and Map Studio API
/// origin, shared by every map of that key and origin
/// (`map.organization.read`), through [loadOrganization], which `MapView`
/// asks as it first draws the map: the answer decides the watermark alone,
/// Geo's `organizationWatermark`. A right-click or a long press opens a readout of
/// the point, reading the terrain there off the elevation tiles
/// (`map.readout.open`).
///
/// Every command has its effect before it returns, and [state] reports a
/// state only where it differs from the one held. The host's `State` creates
/// the engine and closes it in `dispose`; a closed map is inert
/// (`map.engine.closed`).
final class MapEngine
    implements
        Engine<MapState>,
        LayersSelectionTarget,
        GeolocateControlTarget,
        CursorMarkerTarget,
        LegEmphasisTarget {
  /// A map drawing through [client], on [style], a base map's style document
  /// of the app's own, until [setTerrain] or [setStyle] chooses another.
  ///
  /// [terrainVariant] is the variant every terrain of the catalogue is drawn
  /// in until [setTerrainVariant] asks for another. [labelLanguage] is the
  /// language the labels speak, the client's where it is `null`, and the
  /// device's where the client names none, the first language its reader
  /// prefers, read as the map is built, as both native SDKs read it; a
  /// language the tiles do not carry labels in English. Neither is read from
  /// the map's organization. [paint] is how the
  /// map paints what it draws, `MapPaint.standard` unless the app restyles a
  /// copy of it. [glyphs] is the set the map's marker sprites and
  /// its markers' pins are drawn from. [geolocation] is where [locate] asks
  /// for the device's position: the app's own, `InertGeolocation`, or, where
  /// it is `null`, the device's as the renderer drawing the map reaches it.
  /// [requestRules] are the app's own for the requests the renderer makes
  /// for itself, applied after the client's, so a header one sets stands
  /// over the client's.
  ///
  /// A client whose credential the map cannot attach is refused with a
  /// `ConfigurationException` as the engine is built, before the map makes
  /// any request: a secret key, which authenticates no route a map fetches
  /// and belongs on a server, and a session token a function answers, since
  /// the map hands its request hook headers as values set between requests,
  /// so no request of its own could read such a token (SPEC.md sections 8
  /// and 11). A publishable key, its session token a value or the session
  /// engine, and a share token are taken.
  MapEngine(
    Mountaya client, {
    Uri? style,
    tile_schema.TerrainVariant terrainVariant =
        tile_schema.TerrainVariant.light,
    CameraPose camera = const CameraPose(
      center: [0, 0],
      zoom: 0,
      pitch: 0,
      bearing: 0,
    ),
    rest_schema.Language? labelLanguage,
    MapPaint? paint,
    this.glyphs = GlyphSet.marker,
    this.geolocation,
    List<MapRequestRule> requestRules = const [],
  }) : _client = client,
       requestRules = List.unmodifiable(requestRules),
       paint = paint ?? MapPaint.standard,
       _terrainVariantAsked = terrainVariant,
       _shownStyle = style,
       _state = MapState(
         style: style,
         camera: camera,
         labelLanguage: _labelLanguageOf(labelLanguage, client),
         terrainVariant: terrainVariant,
         organizationRead: _publishableKeyOf(client) == null
             ? OrganizationRead.noKey
             : OrganizationRead.waiting,
       ) {
    final credential = client.credential;
    if (credential case PublishableCredential(
      sessionToken: FunctionSessionToken(),
    )) {
      throw ConfigurationException(
        'A map cannot read a session token a function answers: it hands its '
        'request hook headers as values between requests. Give the client '
        'the session token as a value or as SessionTokenEngine.',
      );
    }
    // The one credential left is a secret key: no Flutter build has a symbol
    // for it, so it reaches a map only past that barrier.
    if (credential is! PublishableCredential &&
        credential is! ShareCredential) {
      throw ConfigurationException(
        'A map cannot attach a secret key: a secret key authenticates no '
        'route a map fetches, and belongs on a server. Give the client a '
        'publishable key, with its session token, or a share token.',
      );
    }
  }

  /// The id the points of interest a query answers are drawn under, one
  /// result at a time.
  static const String poisAnalysisId = 'analysis:pois';

  final Mountaya _client;

  /// The client the map draws through, whose credential, language and
  /// identification header the renderer sends the map's own requests with.
  @internal
  Mountaya get client => _client;

  /// The glyph set the map's marker sprites and its markers' pins are drawn
  /// from, fixed for the engine's life.
  final GlyphSet glyphs;

  /// How the map paints what it draws above its base map, fixed for the
  /// engine's life: the itinerary stroke the lines it draws from data take,
  /// and the rank each tile source layer draws at.
  final MapPaint paint;

  /// Where [locate] asks for the device's position, as the app handed it, or
  /// `null` for the device's as the renderer reaches it.
  @internal
  final Geolocation? geolocation;

  /// The app's own rules for the requests the renderer makes for itself, for a
  /// style, a tile, a sprite or a glyph, fixed for the engine's life: each
  /// request whose address a rule's pattern finds is given the rule's headers,
  /// after the client's credential, language and `X-Mountaya-Client`, so a
  /// header a rule sets stands over the client's.
  ///
  /// The renderer hands them to MapLibre's request hook, which applies them on
  /// the platform's side (SPEC.md sections 8 and 11).
  @internal
  final List<MapRequestRule> requestRules;

  /// The device's location services, as the renderer that drew the map last
  /// reached them: what a locate asks where the app handed no geolocation of
  /// its own.
  @internal
  Geolocation? deviceGeolocation;

  /// Whether a camera move a control starts lands at once rather than
  /// travelling there: a zoom step, a reset of north, a fix framed by [locate]
  /// and the ease into a specification's zooms.
  ///
  /// `MapView` and the controls state it from `MediaQuery.disableAnimationsOf`,
  /// so a reader who turned animations off is never carried across the map, as
  /// `sdk-swift`'s engine reads `reducesMotion`; a move the app makes itself,
  /// by [ease], [fly] or [fitBounds], travels as it asks.
  @internal
  bool reducesMotion = false;

  /// Whether a right-click or a long press opens the readout, as the host
  /// leaves it unless it turns it off through `MapView(readout:)`
  /// (`map.readout.open`).
  ///
  /// With it off, no readout opens and nothing is read for one, and the press
  /// is still told to the map's listeners.
  @internal
  bool get isReadoutOn => _isReadoutOn;

  @internal
  set isReadoutOn(bool on) {
    _isReadoutOn = on;
    if (!on) _closeReadout();
  }

  bool _isReadoutOn = true;

  MapState _state;
  final StreamController<MapState> _states =
      StreamController<MapState>.broadcast();
  final StreamController<MapEvent> _events =
      StreamController<MapEvent>.broadcast();
  final StreamController<MapTap> _taps = StreamController<MapTap>.broadcast();

  /// The one layer registry, which ranks every layer the map draws.
  final MapLayerRegistry _registry = MapLayerRegistry();
  bool _closed = false;

  /// What draws the map, or `null` where nothing draws it.
  MapSurface? _surface;

  /// The refusals of access that stand.
  StandingRefusals _standing = const StandingRefusals();

  /// Where a hovering pointer last moved, the point of the canvas and the
  /// place under it, waiting on the next frame.
  (List<double>, List<double>)? _hovering;

  /// The id of every symbol layer of the base map whose label the engine
  /// rewrote.
  final List<String> _relabelled = [];

  /// The requests made of the map's slots.
  final SlotRequests _slots = SlotRequests();

  /// What each slot draws, in the order each slot was first asked for.
  final List<MapContent> _contents = [];

  /// The id of every layer the app hid, kept by its id before the layer is
  /// drawn, across a base-map switch and through a redraw of the content
  /// holding it.
  final List<String> _hiddenLayerIds = [];

  /// The studio scope the catalogue is read for, or `null` for none.
  String? _layersOrganization;

  /// The number of the catalogue read out for the scope named, or `null`.
  int? _manifestRead;

  /// How many catalogue reads the map sent.
  int _manifestReads = 0;

  /// Every load waiting on a catalogue read another load sent.
  final List<Completer<tile_schema.Layers>> _manifestWaiters = [];

  tile_schema.Layers? _layersManifest;

  /// The variant the app asked for last, light until it asks for dark.
  tile_schema.TerrainVariant _terrainVariantAsked;

  /// The organization the map's read answered, or `null`.
  rest_schema.Organization? _organization;

  /// The timer that draws the watermark once one attempt of the organization
  /// read has waited its budget with no answer, while the read is out.
  Timer? _organizationDeadline;

  /// Where the view drawing the map laid it out last, or `null` while none
  /// draws it.
  ShownMap? _shownMap;

  /// Each place the view drawing the map lays it out at, as it changes.
  final StreamController<ShownMap?> _shownMaps =
      StreamController<ShownMap?>.broadcast();

  /// How many readouts opened or closed, of which the latest is open.
  int _readoutRequest = 0;

  /// The signal withdrawing the elevation tiles read for the readout open.
  AbortSignal? _readoutAbort;

  /// The elevation source read for the catalogue held, and the tile template
  /// its TileJSON states, which every readout reads its tiles from.
  (tile_schema.Layers, ElevationSource, String)? _elevationSource;

  /// How many base maps the app asked for, of which the latest is shown.
  int _baseMapRequests = 0;

  /// The terrain a [setTerrain] still reading the catalogue asks for.
  _TerrainAsk? _terrainReading;

  /// The terrain asked for last that the catalogue did not refuse.
  _TerrainAsk? _terrainLastAsked;

  /// The base map's style the renderer last loaded.
  Uri? _shownStyle;

  /// The terrain the renderer last loaded.
  String? _shownTerrain;

  /// Whether the base map the renderer loads next is the one [styleFailed]
  /// gave back, which answers nothing as it loads, until a base map is asked
  /// for again.
  bool _isGivenBack = false;

  /// The slug of the classic overlay drawn.
  String? _overlaySlug;

  /// The classic overlay drawn last and the catalogue it was found in, which
  /// a pin stamps through, or `null` before one is drawn.
  _FoundOverlay? _overlayDrawn;

  /// The instant the time-aware overlays are drawn for, or `null` for none
  /// pinned.
  DateTime? _instant;

  /// Every Data API result the map draws, by the id it is drawn under.
  final Map<String, HeldAnalysis> _analyses = {};

  /// The abort of each query out for a result, by the result's id.
  final List<(String, AbortSignal)> _queryAborts = [];

  /// How many results the map was asked to add, which numbers their ids.
  int _analysisCount = 0;

  /// What each geometry slot written holds.
  final Map<GeometrySlot, SlotGeometry> _geometrySlots = {};

  bool _accessRestrictionsVisible = true;

  @override
  MapState get state => _state;

  @override
  Stream<MapState> subscribe() => _states.stream;

  /// Every event the map tells from the moment a listener begins, in order:
  /// each tap and long press no edit takes, the features a tap lands on and
  /// those a hovering pointer is over, each refusal of access and the end of
  /// the last one standing, each failure of one of the map's own requests, and
  /// each change of the layers catalogue it holds.
  ///
  /// The stream ends at [close], after which nothing is told. A live map asks
  /// MapLibre for the features under a hovering pointer only while the stream
  /// has a listener. It is a method, as [subscribe] is, since each call hands a
  /// listener the events from the moment it begins rather than a value the map
  /// holds.
  Stream<MapEvent> events() => _events.stream;

  /// Every tap told as [MapEventTap], for the view that draws the map, which
  /// reads its own taps here rather than through [events], so that a map no app
  /// listens to asks its renderer nothing as a pointer hovers.
  ///
  /// The stream ends at [close].
  @internal
  Stream<MapTap> get taps => _taps.stream;

  /// Whether something listens for the features under a hovering pointer, a
  /// listener of [events], so that the renderer reads them: a live map asks
  /// MapLibre nothing as a pointer hovers while nothing does.
  @internal
  bool get isHoverHeard => !_closed && _events.hasListener;

  /// Whether the map shows the restricted stretches of the itineraries it
  /// draws, shown until the app hides them
  /// ([setAccessRestrictionsVisibility]).
  bool get isAccessRestrictionsVisible => _accessRestrictionsVisible;

  /// The layers catalogue the map holds, read for the studio scope it names, or
  /// `null` before a read lands and once the scope moved
  /// (`map.layers.manifest`).
  ///
  /// It never reads: [loadLayers] does, and each change is told as
  /// [MapEventLayersChange].
  tile_schema.Layers? get layersManifest => _layersManifest;

  /// Whether a hovering pointer's move waits on the next frame, which a
  /// renderer counts frames for.
  @internal
  bool get isHoverWaiting => _hovering != null;

  /// Shows the base map of a style document of the app's own at [style], or
  /// none, in place of any terrain of the catalogue.
  ///
  /// Everything the map draws above its base map is drawn again on it, each
  /// layer at its rank and a hidden one hidden (`map.basemap.replay`). A
  /// document that does not arrive leaves the base map shown and its content as
  /// they were.
  void setStyle(Uri? style) {
    if (_closed) return;
    _baseMapRequests += 1;
    _terrainReading = null;
    _terrainLastAsked = null;
    _isGivenBack = false;
    _report(
      (state) => state.copyWith(
        style: style,
        terrain: null,
        terrainVariant: _terrainVariantAsked,
      ),
    );
  }

  /// Shows a terrain of the Tile API's catalogue as the base map
  /// (`map.basemap.terrain`): the one of slug [slug], as the catalogue spells it,
  /// or the first it lists where [slug] is `null`, in the variant asked for last,
  /// light until [setTerrainVariant] asks for dark.
  ///
  /// It reads the catalogue through [loadLayers], once for the studio scope the
  /// map names.
  ///
  /// The latest base map asked for wins: one asked for while this one reads
  /// the catalogue is the one shown, and this one completes without
  /// switching. A catalogue read the API refuses access is told as
  /// [MapEventAccessRefused] at the catalogue's address; one failing for any other
  /// reason as [MapEventFailure] (`map.events.access-refused`). Either way it
  /// completes with what the client threw, and with a [MapException] of kind
  /// [MapExceptionKind.terrainNotFound] where the catalogue lists no such terrain,
  /// or none at all; the base map is then left as it was.
  @override
  Future<void> setTerrain([String? slug]) async {
    if (_closed) return;
    _baseMapRequests += 1;
    final request = _baseMapRequests;
    final asked = _TerrainAsk(request, slug);
    _terrainReading = asked;
    _terrainLastAsked = asked;
    final tile_schema.Layers catalogue;
    try {
      catalogue = await loadLayers();
    } on Object catch (failure) {
      if (request == _baseMapRequests) {
        _terrainReading = null;
        if (failure is! MapException) {
          requestFailed(
            layersManifestAddress(_client.baseUrls.tiles.toString()),
            failure is ApiException ? failure.status : null,
            null,
          );
        }
      }
      rethrow;
    }
    if (request == _baseMapRequests) _terrainReading = null;
    final variant = _terrainVariantAsked;
    final found = baseMapOf(catalogue.terrains, slug, variant);
    if (found == null) {
      if (_terrainLastAsked?.request == request) _terrainLastAsked = null;
      throw MapException(MapExceptionKind.terrainNotFound, name: slug ?? '');
    }
    if (request != _baseMapRequests || _closed) return;
    final (terrain, style) = found;
    _isGivenBack = false;
    _report(
      (state) => state.copyWith(
        style: style,
        terrain: terrain.slug,
        terrainVariant: terrainVariantOfStyle(terrain, style) ?? variant,
      ),
    );
  }

  /// Draws the catalogue's terrains in [variant], light or dark, from here on
  /// (`map.basemap.terrain`).
  ///
  /// The terrain the map shows or is switching to, or, on a map that shows none
  /// because the one asked for last did not arrive, that one, is asked for
  /// again in it through [setTerrain]. Under a style of the app's own, and
  /// before any terrain, nothing is switched, and the next terrain is drawn in
  /// [variant].
  Future<void> setTerrainVariant(tile_schema.TerrainVariant variant) async {
    if (_closed) return;
    _terrainVariantAsked = variant;
    final shown = _state;
    final again =
        _terrainReading ??
        (shown.terrain != null
            ? _TerrainAsk(_baseMapRequests, shown.terrain)
            : (shown.style == null ? _terrainLastAsked : null));
    if (again == null) {
      _report((state) => state.copyWith(terrainVariant: variant));
      return;
    }
    await setTerrain(again.slug);
  }

  /// The slug of the catalogue terrain the base map is, or `null` under a
  /// style of the app's own and before any terrain.
  @override
  String? get terrain => _state.terrain;

  /// Answers the layers catalogue, read through the client for the studio
  /// scope [setLayersOrganization] names, and held: every terrain, overlay and
  /// enrichment the credential draws (`map.layers.manifest`).
  ///
  /// It is read once for the scope and shared by every load until the scope
  /// moves: a load made while a read is out waits on that read. Each read
  /// that lands is told as [MapEventLayersChange]. A read that fails is kept by
  /// nobody, so the next load reads again. A read that lands, or fails, after
  /// the scope moved is another scope's, and every load waiting on it is
  /// answered the current scope's catalogue instead. A closed map reads
  /// nothing more: it answers the catalogue it held, and refuses with a
  /// [MapException] of kind [MapExceptionKind.closed] where it held none.
  @override
  Future<tile_schema.Layers> loadLayers() async {
    if (_layersManifest case final held?) return held;
    if (_closed) {
      throw const MapException(MapExceptionKind.closed, name: 'loadLayers');
    }
    if (_manifestRead != null) return _waitForLayers();
    return _readLayers();
  }

  /// Names the studio scope the layers catalogue is read for: an organization,
  /// sent as `organization_id`, or `null`, or the empty text, for the read that
  /// names none (`map.layers.manifest`).
  ///
  /// Moving the scope drops the catalogue held, which [layersManifest] then reads
  /// as `null` and [MapEventLayersChange] tells. Naming the scope the map already
  /// reads for changes nothing.
  void setLayersOrganization(String? organizationId) {
    if (_closed) return;
    final named = organizationId == null || organizationId.isEmpty
        ? null
        : organizationId;
    if (named == _layersOrganization) return;
    _layersOrganization = named;
    _manifestRead = null;
    if (_layersManifest == null) return;
    _layersManifest = null;
    _tell(const MapEventLayersChange(null));
  }

  /// Moves the camera to [target] at once: the members it states, every
  /// other kept where the camera has it (`map.camera.pose`).
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.positionRefused] where
  /// the centre is not two finite numbers, the latitude from -90 to 90, and of
  /// kind [MapExceptionKind.numberRefused] where the zoom, the bearing or the pitch
  /// is not a finite number; nothing moves.
  void jump(CameraTarget target) => _move(target, CameraMotion.jump);

  /// Moves the camera to [target] along a straight ease, as [jump] reads it
  /// and refuses what it refuses.
  void ease(CameraTarget target) => _move(target, const CameraMotion.ease());

  /// Moves the camera to [target] along the curved flight that pulls out and
  /// back in, as [jump] reads it and refuses what it refuses.
  void fly(CameraTarget target) => _move(target, CameraMotion.fly);

  /// Moves the camera to frame [bounds], `[west, south, east, north]` in
  /// degrees, with the padding, the ceiling and the duration [fit] states
  /// (`map.camera.fit-options`): facing north at the highest zoom at which
  /// the box fits the canvas less its padding, within the zoom window and
  /// under the fit's ceiling, keeping its pitch.
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.numberRefused] for a fit
  /// [CameraFit] refuses, and of kind [MapExceptionKind.positionRefused] where the
  /// box is not four finite numbers; nothing moves.
  void fitBounds(List<double> bounds, [CameraFit fit = const CameraFit()]) {
    if (_closed) return;
    final read = readCameraFit(fit);
    final box = normalizeBoundingBox(bounds);
    if (!box.every((edge) => edge.isFinite)) {
      throw MapException(
        MapExceptionKind.positionRefused,
        name: bounds.toString(),
      );
    }
    _frame(box, read);
  }

  /// Eases the camera one zoom in from the zoom it stands at, unrounded and
  /// held within the zoom window, its centre, bearing and pitch kept
  /// (`map.camera.control-moves`), over a quarter of a second, and at once
  /// where the reader turned animations off.
  void zoomIn() => _controlMove(ControlMove.zoomIn);

  /// Eases the camera one zoom out from the zoom it stands at, unrounded and
  /// held within the zoom window, its centre, bearing and pitch kept, as
  /// [zoomIn] eases it.
  void zoomOut() => _controlMove(ControlMove.zoomOut);

  /// Eases the camera back to facing north and looking straight down, its
  /// bearing and its pitch turned to 0, its centre and zoom kept, over a
  /// second, and at once where the reader turned animations off.
  void resetNorth() => _controlMove(ControlMove.resetNorth);

  /// Eases the camera into [window], the zooms a specification paints
  /// across: a camera below it moves up to its floor and one above it down to
  /// its ceiling, and one inside it stays, at once where the reader turned
  /// animations off.
  void easeIntoZoomRange(ZoomBounds window) {
    if (_closed) return;
    final zoom = zoomIntoRange(_state.camera.zoom, window);
    if (zoom == null) return;
    _move(
      CameraTarget(zoom: zoom),
      reducesMotion ? CameraMotion.jump : const CameraMotion.ease(_zoomEase),
    );
  }

  /// Asks the device for its position, one fix, through the map's geolocation,
  /// and frames it within the box its accuracy spans, at `locateMaxZoom` at most,
  /// answering the position (`map.camera.locate`).
  ///
  /// It never asks for location access. The camera eases to the fix at the
  /// renderer's own pace, and moves at once where the reader turned animations
  /// off.
  ///
  /// It completes with a [MapException] of kind [MapExceptionKind.fixRefused]
  /// where the geolocation answers no fix, naming its reason, nothing moved;
  /// and of kind [MapExceptionKind.closed] on a closed map, which asks the device
  /// nothing.
  @override
  Future<List<double>> locate() async {
    if (_closed) {
      throw const MapException(MapExceptionKind.closed, name: 'locate');
    }
    final fix = await _locationSeam.locate();
    switch (fix) {
      case GeolocationRefused(:final reason):
        throw MapException(
          MapExceptionKind.fixRefused,
          name: 'locate',
          reason: reason,
        );
      case GeolocationLocated(:final position, :final accuracyMeters):
        final radius = accuracyMeters.isFinite && accuracyMeters > 0
            ? accuracyMeters
            : 0.0;
        final box = normalizeBoundingBox(accuracyBounds(position, radius));
        if (box.every((edge) => edge.isFinite)) {
          _frame(
            box,
            CameraFit(
              maxZoom: locateMaxZoom,
              duration: reducesMotion ? Duration.zero : null,
            ),
          );
        }
        return position;
    }
  }

  /// Reads, through the map's geolocation and without asking anyone, whether
  /// the standing permission refuses a fix: `true` where it answers
  /// `GeolocationPermission.denied`, and `false` where it is granted, never
  /// asked for, or cannot be known.
  ///
  /// A closed map still answers it.
  @override
  Future<bool> isLocationRefused() async =>
      await _locationSeam.permission() == GeolocationPermission.denied;

  Geolocation get _locationSeam =>
      geolocation ?? deviceGeolocation ?? const InertGeolocation();

  /// Holds the camera within a pan lock, `[west, south, east, north]` in
  /// degrees, or lifts the lock where [bounds] is `null`.
  ///
  /// The lock is read as a box is: each axis ordered low to high, one
  /// crossing the antimeridian written with its east edge past 180, and a box
  /// a turn or more wide the whole world a hair under a turn. It throws a
  /// [MapException] of kind [MapExceptionKind.maxBoundsRefused] where the lock so
  /// read encloses no area, and the map is left as it was.
  void setMaxBounds(List<double>? bounds) {
    if (_closed) return;
    if (bounds == null) {
      _report((state) => state.copyWith(maxBounds: null));
      return;
    }
    final box = normalizeBoundingBox(bounds);
    final List<double> lock;
    if (box[2] - box[0] >= _degreesPerTurn) {
      final longitudes = maxBoundsLongitudes(box[0], box[2]);
      lock = [longitudes[0], box[1], longitudes[1], box[3]];
    } else {
      lock = box;
    }
    if (refusesMaxBounds(lock)) {
      throw MapException(
        MapExceptionKind.maxBoundsRefused,
        name: bounds.toString(),
      );
    }
    _report((state) => state.copyWith(maxBounds: lock));
  }

  /// Moves the zoom window the camera is held to, each limit as [min] and [max] state
  /// it (`map.camera.zoom-window`): a limit left [ZoomLimit.kept] stays where the map
  /// holds it, one [ZoomLimit.released] goes back to the renderer's own, MapLibre
  /// Native's floor of 0 and ceiling of 25.5, and one given a zoom moves to it.
  ///
  /// A camera outside the window is brought to its nearest end.
  ///
  /// A call that moves the window reports one state; one that leaves it as
  /// it is reports none. It throws, with nothing applied, a [MapException] of
  /// kind [MapExceptionKind.numberRefused] where a limit is not finite, and of kind
  /// [MapExceptionKind.zoomBoundsRefused] where the floor lies under the renderer's or
  /// above the ceiling.
  void setZoomBounds({
    ZoomLimit min = ZoomLimit.kept,
    ZoomLimit max = ZoomLimit.kept,
  }) {
    if (_closed) return;
    final window = zoomWindowAfter(
      _state.zoomBounds,
      min,
      max,
      _rendererZoomLimits,
    );
    final camera = _held(_state.camera, window);
    if (camera != _state.camera) _closeReadout();
    _report((state) => state.copyWith(zoomBounds: window, camera: camera));
  }

  /// Labels the map in [language], read as a label language is, or, where it is
  /// `null`, in the client's language, else in the device's, read again now.
  ///
  /// It relabels the base map's labels alone, never a layer the map placed, and
  /// again on every base map a switch brings in (`map.style.label-scope`).
  void setLabelLanguage(rest_schema.Language? language) {
    if (_closed) return;
    _report(
      (state) =>
          state.copyWith(labelLanguage: _labelLanguageOf(language, _client)),
    );
    _relabelBaseMap();
  }

  /// What the map credits (`map.style.attribution`): Mountaya, always and
  /// first, then each source it draws by the credit that source states, the
  /// base map's in the order its renderer reads them and then the map's own
  /// in the order they were added, each credit once by its exact text and a
  /// blank one left out.
  List<String> get credits {
    final shown = _state;
    final own = [
      for (final source in shown.sources)
        CreditedSource(
          source.attribution,
          isDrawn: shown.layers.any(
            (layer) =>
                layer.source == source.id && _draws(layer, shown.camera.zoom),
          ),
        ),
    ];
    return mapCredits([...?_surface?.baseSources, ...own]);
  }

  /// Adds a source the map's layers may draw from, replacing the one of its
  /// id in its place.
  void addSource(MapSource source) {
    _report(
      (state) => state.copyWith(sources: _withSource(state.sources, source)),
    );
  }

  /// Takes off the source of id [id] and every layer drawing from it.
  void removeSource(String id) {
    if (_closed) return;
    _registry.removeLayers(id);
    final layers = _registry.layers;
    _report(
      (state) => state.copyWith(
        sources: [
          for (final source in state.sources)
            if (source.id != id) source,
        ],
        layers: layers,
      ),
    );
  }

  /// Draws [layer] at its rank, through the one layer registry
  /// (`map.layers.rank-insertion`): beneath the lowest layer of a greater rank
  /// and above every other.
  ///
  /// A layer the app hid by its id is drawn hidden, and the map draws it again
  /// on every base map a switch brings in, until [removeLayer] takes it off.
  void addLayer(MapLayer layer) {
    if (_closed) return;
    _registry.add(_isHidden(layer.id) ? layer.withVisibility(_hidden) : layer);
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Merges a patch onto the layer drawn under [id], in its place
  /// (`map.engine.patch`): a member [paint] or [layout] states replaces the
  /// one held, or is added where none was, `null`, `false`, `0` and the empty
  /// string included, and a member it never states leaves the one held as it
  /// is.
  ///
  /// ```dart
  /// map.editLayer('route', paint: MapPatch()..['line-color'] = '#228be6');
  /// ```
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.layerNotFound] where no
  /// layer is drawn under [id], the map left as it was.
  void editLayer(String id, {MapPatch? paint, MapPatch? layout}) {
    if (_closed) return;
    final layer = _registry.layer(id);
    if (layer == null) {
      throw MapException(MapExceptionKind.layerNotFound, name: id);
    }
    _registry.replace(
      id,
      layer.withProperties(
        paint: {...layer.paint, ...?_statedOf(paint)},
        layout: {...layer.layout, ...?_statedOf(layout)},
      ),
    );
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Takes off the layer drawn under [id], and forgets whether the app hid
  /// it.
  void removeLayer(String id) {
    if (_closed) return;
    _hiddenLayerIds.remove(id);
    if (!_registry.remove(id)) return;
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Draws the itinerary of id [id], its specification read through the
  /// client, in place of the itinerary drawn before, and answers whether it
  /// drew (`map.slots.latest-request`).
  ///
  /// The latest call draws, whatever order the reads answer in: a read that
  /// answers after a later call for the itinerary, or after
  /// [clearItinerary], draws nothing, and the call answers `false`. A call is
  /// withdrawn through [signal]: withdrawn before it drew, it completes with
  /// the signal's reason and gives the itinerary back to the call it
  /// superseded; withdrawn once it drew, it changes nothing. A call a later
  /// one superseded waits for that one to draw, end or be withdrawn before it
  /// answers.
  ///
  /// Where [fit] is given, the itinerary's geometry is read beside it, and
  /// the camera frames the box its segments span once the call drew. The fit
  /// is read before anything is read or drawn. A closed map reads and draws
  /// nothing, and answers `false`.
  Future<bool> setItinerary(
    String id, {
    CameraFit? fit,
    AbortSignal? signal,
  }) async {
    if (_closed) return false;
    final framing = fit == null ? null : readCameraFit(fit);
    final options = RequestOptions(signal: signal);
    final loaded = await _load(ContentSlot.itinerary, signal, () async {
      if (framing == null) {
        final specification = await _client.tiles.getItinerarySpecification(
          itinerary_id: id,
          options: options,
        );
        return _SlotLoad(specification.data);
      }
      final (specification, itinerary) = await (
        _client.tiles.getItinerarySpecification(
          itinerary_id: id,
          options: options,
        ),
        _client.studio.itineraries.getItinerary(
          itinerary_id: id,
          options: options,
        ),
      ).wait;
      return _SlotLoad(
        specification.data,
        itineraryBounds(itinerary.data.segments),
      );
    });
    if (loaded == null) return false;
    if (framing != null && loaded.bounds != null) {
      _frameBox(loaded.bounds ?? const [], framing);
    }
    return true;
  }

  /// Takes off the itinerary drawn, and a read still out for one draws
  /// nothing.
  void clearItinerary() => _unmount(ContentSlot.itinerary);

  /// Draws the collection of id [id], every itinerary and zone it holds, in
  /// place of the collection drawn before, and answers whether it drew, as
  /// [setItinerary] reads, draws, is withdrawn and refuses.
  ///
  /// Where [fit] is given, the camera frames the box the specification states
  /// once the call drew.
  Future<bool> setCollection(
    String id, {
    CameraFit? fit,
    AbortSignal? signal,
  }) async {
    if (_closed) return false;
    final framing = fit == null ? null : readCameraFit(fit);
    final loaded = await _load(ContentSlot.collection, signal, () async {
      final specification = await _client.tiles.getCollectionSpecification(
        collection_id: id,
        options: RequestOptions(signal: signal),
      );
      return _SlotLoad(
        specification.data,
        specificationBounds(specification.data.bbox),
      );
    });
    if (loaded == null) return false;
    if (framing != null && loaded.bounds != null) {
      _frameBox(loaded.bounds ?? const [], framing);
    }
    return true;
  }

  /// Takes off the collection drawn, and a read still out for one draws
  /// nothing.
  void clearCollection() => _unmount(ContentSlot.collection);

  /// Switches on or off the itineraries of the credential's scope, their
  /// specification read through the client (`map.slots.latest-request`).
  ///
  /// Switched on while they are drawn, it reads nothing; switched off, a read
  /// still out draws nothing.
  Future<void> setItineraries({required bool shown}) => _toggle(
    ContentSlot.itineraries,
    shown,
    () async => (await _client.tiles.getItinerariesSpecification()).data,
  );

  /// Switches on or off the zones of the credential's scope, as
  /// [setItineraries] switches the itineraries.
  Future<void> setZones({required bool shown}) => _toggle(
    ContentSlot.zones,
    shown,
    () async => (await _client.tiles.getZonesSpecification()).data,
  );

  /// Draws a specification the app already holds, under a [name] of its own, in
  /// place of what that name drew before: each of its sources, and each of
  /// their layers at the rank its source layer declares in the map's paint, in
  /// the order it lists them (`map.specification.style`), with the restricted
  /// stretches of each source that draws an itinerary line.
  ///
  /// A layer the app hid by its id is drawn hidden.
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.typeRefused] where a
  /// source is of a type the contract does not declare, and nothing of the
  /// specification is drawn.
  void setSpecification(
    tile_schema.TileSpecification specification,
    String name,
  ) {
    if (_closed) return;
    final slot = ContentSlot.specification(name);
    _slots.take(slot);
    _mount(specification, slot);
  }

  /// Takes off the specification drawn under [name], and forgets whether the
  /// app hid any of its layers.
  void removeSpecification(String name) =>
      _unmount(ContentSlot.specification(name));

  /// Takes off every specification drawn under a name of the app's own.
  void clearSpecifications() {
    for (final name in specifications) {
      _unmount(ContentSlot.specification(name));
    }
  }

  /// The name of every specification drawn under a name of the app's own, in
  /// the order each was first drawn.
  List<String> get specifications => [
    for (final content in _contents)
      if (content.slot.kind == const ContentSlot.specification('').kind)
        content.slot.name,
  ];

  /// Draws the classic overlay of slug [slug], as the layers catalogue lists
  /// it, in place of the one drawn before, and eases the camera into the
  /// zooms it paints across (`map.overlays.composition`).
  ///
  /// It completes with what [loadLayers] throws, with a [MapException] of
  /// kind [MapExceptionKind.kindMismatch] where the catalogue holds the slug as an
  /// enrichment, and of kind [MapExceptionKind.overlayNotFound] where it holds it
  /// under neither kind, the overlay drawn left as it was.
  @override
  Future<void> setOverlay(String slug) async {
    if (_closed) return;
    final found = await _overlay(
      slug,
      OverlayKind.classic,
      ContentSlot.overlay,
    );
    if (found == null) return;
    _draw(found.overlay, ContentSlot.overlay, tiles: _stampedTiles(found));
    _overlaySlug = found.overlay.slug;
    _overlayDrawn = found;
  }

  /// Takes off the classic overlay drawn.
  @override
  Future<void> clearOverlay() async {
    _unmount(ContentSlot.overlay);
  }

  /// The slug of the classic overlay drawn, or `null` where none is.
  @internal
  String? get overlay =>
      _contents.any((content) => content.slot == ContentSlot.overlay)
      ? _overlaySlug
      : null;

  /// Draws the enrichment of slug [slug] on top of whatever is drawn, and eases
  /// the camera into the zooms it paints across (`map.overlays.composition`).
  ///
  /// Enrichments stack, each under its own slug in the order first added, so
  /// one added again keeps its place. It refuses as [setOverlay] does, a
  /// classic overlay's slug as [MapExceptionKind.kindMismatch].
  @override
  Future<void> addEnrichment(String slug) async {
    if (_closed) return;
    final found = await _overlay(
      slug,
      OverlayKind.enrichment,
      ContentSlot.enrichment(slug),
    );
    if (found == null) return;
    _draw(found.overlay, ContentSlot.enrichment(found.overlay.slug));
  }

  /// Takes off the enrichment of slug [slug], and one still being found in
  /// the catalogue draws nothing.
  @override
  Future<void> removeEnrichment(String slug) async {
    _unmount(ContentSlot.enrichment(slug));
  }

  /// Takes off every enrichment, those still being found in the catalogue
  /// included.
  void clearEnrichments() {
    final cleared = [..._slots.requestedSlots];
    for (final content in _contents) {
      if (!cleared.contains(content.slot)) cleared.add(content.slot);
    }
    for (final slot in cleared) {
      if (slot.kind == const ContentSlot.enrichment('').kind) _unmount(slot);
    }
  }

  /// The slug of every enrichment drawn, in the order each was first added.
  List<String> get enrichments => [
    for (final content in _contents)
      if (content.slot.kind == const ContentSlot.enrichment('').kind)
        content.slot.name,
  ];

  /// Draws the classic overlay the server stamps for [instant], or, where it
  /// is `null`, from the manifest's own addresses (`map.overlays.instant`).
  ///
  /// The classic overlay drawn is asked again for the instant pinned last
  /// where the catalogue says the server resolves its time: each address of
  /// its sources is stamped as `timestampedSources` stamps it, its sources
  /// replaced under the layers drawing from them, which stand where they
  /// stood, since MapLibre fixes a source's addresses as it builds it. An
  /// overlay drawn later is stamped as it is drawn, a base-map switch keeps
  /// the addresses asked for, and a cleared overlay leaves the pin held. An
  /// enrichment and a classic overlay the server does not stamp are drawn
  /// from the manifest's addresses whatever is pinned. With none pinned the
  /// map draws the manifest's own addresses, which the Tile API answers for
  /// the moment each tile arrives, so a device whose clock runs fast or slow
  /// still draws the present. A stamped tile refused is told as any request
  /// of the map's own is, at the address it was asked at
  /// (`map.events.access-refused`). The pin is the state's too,
  /// `MapState.instant`, which a readout open on the map states its moment
  /// by, so the moment follows each pin while the readout stands.
  @override
  Future<void> setInstant(DateTime? instant) async {
    if (_closed) return;
    _instant = instant;
    final drawn = _overlayDrawn;
    final content = _contentOf(ContentSlot.overlay);
    if (drawn == null || content == null) {
      _report((state) => state.copyWith(instant: instant));
      return;
    }
    final tiles = _stampedTiles(drawn);
    final sources = {
      for (final source in drawn.overlay.sources)
        source.id: switch (tiles[source.id]) {
          final stamped? => MapSource.fromTile(source).withTiles(stamped),
          null => MapSource.fromTile(source),
        },
    };
    _report((state) {
      final next = [
        for (final source in state.sources)
          switch (sources[source.id]) {
            final asked?
                when content.sourceIds.contains(source.id) && asked != source =>
              asked,
            _ => source,
          },
      ];
      // A source asked for as it is drawn stays the very one, and the list
      // with it where none moved, so a renderer that drew them knows them by
      // identity and draws nothing anew for a pin the server does not stamp.
      final moved = next.indexed.any(
        (entry) => !identical(entry.$2, state.sources[entry.$1]),
      );
      return state.copyWith(instant: instant, sources: moved ? next : null);
    });
  }

  /// The instant the map's time-aware overlays are drawn for, as
  /// [setInstant] pinned it last, or `null` for none.
  DateTime? get instant => _instant;

  /// Shows or hides the layer of id [id], the app's word kept by that id
  /// (`map.layers.visibility`): before the layer is drawn, so it is born
  /// hidden, across a base-map switch, and through a redraw of the content
  /// holding it, until that content is cleared, which forgets it.
  void setLayerVisibility(String id, {required bool visible}) {
    if (_closed) return;
    _writeVisibility(id, visible: visible);
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Whether the app's word on the layer of id [id] is shown, which it is
  /// until the app hides it.
  bool isLayerVisible(String id) => !_isHidden(id);

  /// Answers the concepts the map draws, named by the layers catalogue's keys
  /// (`map.layers.keys`): each listed once, in the order its content was
  /// first asked for and its layers listed, and narrowed, where [rank] names
  /// a band, to those with a layer drawn at that rank.
  List<String> drawnLayerKeys({int? rank}) {
    final keys = <String>[];
    for (final content in _contents) {
      for (final id in content.layerIds) {
        final layer = _registry.layer(id);
        final key = layer?.key;
        if (layer == null || key == null) continue;
        if ((rank == null || layer.rank == rank) && !keys.contains(key)) {
          keys.add(key);
        }
      }
    }
    return keys;
  }

  /// Answers the id of every drawn layer carrying the concept [key], in the
  /// order its content was first asked for and its layers listed.
  List<String> layerIds(String key) {
    final ids = <String>[];
    for (final content in _contents) {
      for (final id in content.layerIds) {
        if (_registry.layer(id)?.key == key && !ids.contains(id)) ids.add(id);
      }
    }
    return ids;
  }

  /// Shows or hides every layer drawing the concept [key], as
  /// [setLayerVisibility] shows or hides one.
  void setKeyVisibility(String key, {required bool visible}) {
    if (_closed) return;
    for (final id in layerIds(key)) {
      _writeVisibility(id, visible: visible);
    }
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Whether the concept [key] is shown: while none of its layers is hidden,
  /// so a key that draws nothing reads as shown.
  bool isKeyVisible(String key) => !layerIds(key).any(_isHidden);

  /// Shows or hides the restricted stretches of every itinerary the map draws,
  /// from here on and across a base-map switch (`map.road-access.layers`).
  ///
  /// Their layers stay drawn while hidden, and a stretch layer the app hid by
  /// its id stays hidden either way.
  void setAccessRestrictionsVisibility({required bool visible}) {
    if (_closed || visible == _accessRestrictionsVisible) return;
    _accessRestrictionsVisible = visible;
    for (final content in _contents) {
      for (final id in content.restrictionLayerIds) {
        final layer = _registry.layer(id);
        if (layer == null) continue;
        _registry.replace(
          id,
          layer.withVisibility(visible && !_isHidden(id) ? _visible : _hidden),
        );
      }
    }
    final layers = _registry.layers;
    _report((state) => state.copyWith(layers: layers));
  }

  /// Answers the features the map drew at [point] of the canvas, `[x, y]` in
  /// logical pixels from its top left corner, topmost first: those of the
  /// layers it placed, in every band, never the base map's, each once for each
  /// layer that drew it (`map.query.layers`, `map.query.feature-shape`).
  ///
  /// A map nothing draws, or a closed one, answers none.
  List<QueriedFeature> featuresAt(List<double> point) =>
      _query(PointQuery.features, point);

  /// Answers the points of interest the map drew at [point].
  List<QueriedFeature> poisAt(List<double> point) =>
      _query(PointQuery.pois, point);

  /// Answers the zones the map drew at [point].
  List<QueriedFeature> zonesAt(List<double> point) =>
      _query(PointQuery.zones, point);

  /// Answers an itinerary's routed lines and waypoints the map drew at
  /// [point].
  List<QueriedFeature> itinerariesAt(List<double> point) =>
      _query(PointQuery.itineraries, point);

  /// Asks the renderer for the features the map drew at [point] of the
  /// canvas now, and answers them once it has read them, as [featuresAt]
  /// would: the layers it placed, in every band, never the base map's,
  /// topmost first, each once for each layer that drew it.
  ///
  /// [featuresAt] answers at once, which a live map can do only for the point
  /// of the last tap or hover it told, where it read the features ahead,
  /// since MapLibre answers its queries later. This asks the live renderer at
  /// any point, and a map drawn on `ScriptedMapSurface` answers it as it
  /// answers [featuresAt]. A map nothing draws, or a closed one, answers
  /// none, and so does one closed while the renderer reads.
  Future<List<QueriedFeature>> queryFeaturesAt(List<double> point) async {
    if (_closed) return const [];
    final surface = _surface;
    if (surface == null) return const [];
    final layers = queryLayerIds(
      PointQuery.features,
      _registry.placement,
      surface.holdsLayer,
    );
    if (layers == null) return const [];
    final found = await surface.queryRenderedFeatures(point, layers);
    return _closed ? const [] : found;
  }

  /// The layers a point [query] asks the renderer about now
  /// (`map.query.layers`), none where none is left, which a renderer that
  /// reads ahead of a gesture reads.
  @internal
  List<String> pointQueryLayers(PointQuery query) {
    if (_closed) return const [];
    final surface = _surface;
    if (surface == null) return const [];
    return queryLayerIds(query, _registry.placement, surface.holdsLayer) ??
        const [];
  }

  /// Answers the point of the canvas [position] is drawn at, `[x, y]` in
  /// logical pixels.
  ///
  /// A map nothing draws, or a closed one, has no projection, and answers
  /// `[NaN, NaN]`.
  List<double> project(List<double> position) {
    if (_closed) return _noPoint;
    return _surface?.projection.point(position) ?? _noPoint;
  }

  /// Answers the position drawn at [point] of the canvas.
  ///
  /// A map nothing draws, or a closed one, answers `[NaN, NaN]`.
  List<double> unproject(List<double> point) {
    if (_closed) return _noPoint;
    return _surface?.projection.position(point) ?? _noPoint;
  }

  /// Answers the ground's elevation at [position], in metres: the Data API's
  /// terrain sample there, asked for its elevation alone, and `null` where the
  /// answer holds no sample or the sample states none, 0 being an elevation
  /// (`map.query.elevation-at`).
  ///
  /// It is never read off the drawn terrain, and a closed map still answers it,
  /// since it reads through the client.
  Future<double?> elevationAt(List<double> position) async {
    final answer = await _client.data.terrainSamples(
      input: data_schema.TerrainSamplesInput(locations: [position]),
      select: _elevationAlone,
    );
    final samples = answer.samples;
    if (samples == null || samples.isEmpty) return null;
    return samples.first.elevation;
  }

  /// Pins [marker] above everything the map draws, on top of every other, in
  /// place of the marker pinned under its id where one is
  /// (`map.marker.lifecycle`).
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.positionRefused] where
  /// the position's first two numbers are not finite, its latitude lies
  /// outside -90 to 90, or it holds fewer than two numbers or more than
  /// three, and whatever is pinned is left as it was.
  @override
  void addMarker(MapMarker marker) {
    if (_closed) return;
    final shown = marker.copyWith(
      position: _placeAt(marker.position, marker.id),
    );
    _report(
      (state) => state.copyWith(
        markers: [
          for (final held in state.markers)
            if (held.id != shown.id) held,
          shown,
        ],
      ),
    );
  }

  /// Changes the marker pinned under [id], which keeps its place among the
  /// others: each member given replaces the one held, and each left `null`
  /// leaves it as it is (`map.marker.lifecycle`).
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.markerNotFound] where no
  /// marker is pinned under [id], and of kind [MapExceptionKind.positionRefused] where
  /// [position] is refused as [addMarker] refuses one.
  @override
  void editMarker(
    String id, {
    List<double>? position,
    String? color,
    String? glyph,
    String? label,
  }) {
    if (_closed) return;
    final markers = _state.markers;
    final index = markers.indexWhere((marker) => marker.id == id);
    if (index < 0) {
      throw MapException(MapExceptionKind.markerNotFound, name: id);
    }
    final edited = markers[index].copyWith(
      position: position == null ? null : _placeAt(position, id),
      color: color,
      glyph: glyph,
      label: label,
    );
    _report(
      (state) => state.copyWith(markers: [...state.markers]..[index] = edited),
    );
  }

  /// Takes off the marker pinned under [id].
  @override
  void removeMarker(String id) {
    _report(
      (state) => state.copyWith(
        markers: [
          for (final marker in state.markers)
            if (marker.id != id) marker,
        ],
      ),
    );
  }

  /// Takes off every marker.
  void clearMarkers() {
    _report((state) => state.copyWith(markers: const []));
  }

  /// Draws [geometry] in [slot], in [color], the slot's own where it is `null`,
  /// or takes the slot down where [geometry] is `null` (`map.geometry.slots`).
  ///
  /// Writing one slot never clears another.
  @override
  void setGeometry(
    GeoJsonGeometry? geometry,
    GeometrySlot slot, {
    String? color,
  }) {
    _write(SlotGeometry(geometry: geometry, color: color ?? slot.color), slot);
  }

  /// Changes what [slot] holds: [geometry] where it is given, and [color]
  /// where it is given, keeping the one it does not name.
  void editGeometry(
    GeometrySlot slot, {
    GeoJsonGeometry? geometry,
    String? color,
  }) {
    final holding = this.geometry(slot);
    _write(
      SlotGeometry(
        geometry: geometry ?? holding.geometry,
        color: color ?? holding.color,
      ),
      slot,
    );
  }

  /// Takes [slot] down, and gives it back its own colour.
  @override
  void clearGeometry(GeometrySlot slot) {
    _write(SlotGeometry(geometry: null, color: slot.color), slot);
  }

  /// Answers what [slot] holds: its geometry, `null` where it draws none, and
  /// its colour.
  SlotGeometry geometry(GeometrySlot slot) =>
      _geometrySlots[slot] ?? SlotGeometry(geometry: null, color: slot.color);

  /// Draws [highlight], the result a reader picked from a search, above
  /// everything else on the map in [accent], in place of the one drawn before,
  /// or takes it down at once where it is `null`
  /// (`map.search.result-highlight`).
  ///
  /// [accent] is the elements' `accent` token as the host's tokens read it
  /// under the colour scheme in force; the standard light one where a caller
  /// hands none.
  void setSearchHighlight(SearchHighlight? highlight, {HexColor? accent}) {
    if (_closed) return;
    if (highlight == null) {
      _unmount(ContentSlot.searchHighlight);
      return;
    }
    final (features, layers) = searchHighlightLayers(
      highlight,
      accent ??
          themeTokenValue(ElementTokens.standard.accent, ThemeScheme.light),
      hasPointGlyph: glyphs.markup.containsKey(searchHighlightPlaceGlyph),
    );
    _mountGeoJson(
      features,
      searchHighlightSourceId,
      layers,
      ContentSlot.searchHighlight,
    );
  }

  /// Draws routed directions under an id of their own, asking the client for
  /// them with [input], and answers the id and the result
  /// (`map.analysis.slots`).
  ///
  /// Results of one kind accumulate, each removed alone by [removeAnalysis].
  /// Where [fit] is given, the camera then frames what the result draws. A
  /// result the app already holds is drawn by [addDirectionsResult], which asks
  /// nothing.
  ///
  /// A clear or a removal made while the query is out cancels it, and the
  /// call completes with a [MapException] of kind [MapExceptionKind.cancelled]
  /// (`map.analysis.requests`). It refuses a fit [fitBounds] refuses before
  /// anything is asked.
  Future<AnalysisHandle<data_schema.DirectionsResult>> addDirections(
    data_schema.DirectionsInput input, {
    CameraFit? fit,
  }) => _addAnalysis(_directions, null, input, null, 0, fit);

  /// Draws [result], directions handed over, under an id of their own, asking
  /// nothing, and answers the id and the result, as [addDirections] draws them:
  /// the second input of `map.analysis.slots`, which takes a name of its own
  /// where Dart cannot overload.
  ///
  /// A result drawn so holds no input, so an edit asking again refuses it with
  /// kind [MapExceptionKind.noInput].
  Future<AnalysisHandle<data_schema.DirectionsResult>> addDirectionsResult(
    data_schema.DirectionsResult result, {
    CameraFit? fit,
  }) => _addAnalysis(_directions, null, null, result, 0, fit);

  /// Asks again for the directions drawn under [id], with [patch] applied to the input
  /// they were asked with, and redraws them, answering the new result
  /// (`map.analysis.edit`).
  ///
  /// With no patch it redraws the result held under the draw options it states, asking
  /// nothing.
  ///
  /// It refuses with a [MapException] of kind [MapExceptionKind.analysisNotFound]
  /// where nothing is drawn under [id], of kind [MapExceptionKind.kindMismatch] where a
  /// result of another kind is, and of kind [MapExceptionKind.noInput] where a
  /// patch is given for a result drawn from one handed over.
  Future<data_schema.DirectionsResult> editDirections(
    String id, {
    data_schema.DirectionsInput Function(data_schema.DirectionsInput)? patch,
    CameraFit? fit,
  }) => _editAnalysis(_directions, id, patch, null, fit);

  /// Takes off every directions result, and cancels every query of one
  /// still out.
  void clearDirections() => _clearAnalyses(AnalysisKind.directions);

  /// Draws suggested itineraries asked for with [input], the one at [chosen]
  /// solid and the rest dashed alternatives, as [addDirections] draws and
  /// answers.
  Future<AnalysisHandle<data_schema.SuggestionsResult>> addSuggestions(
    data_schema.SuggestionsInput input, {
    int chosen = 0,
    CameraFit? fit,
  }) => _addAnalysis(_suggestions, null, input, null, chosen, fit);

  /// Draws [result], suggestions handed over, the one at [chosen] solid,
  /// asking nothing, as [addDirectionsResult] draws and answers.
  Future<AnalysisHandle<data_schema.SuggestionsResult>> addSuggestionsResult(
    data_schema.SuggestionsResult result, {
    int chosen = 0,
    CameraFit? fit,
  }) => _addAnalysis(_suggestions, null, null, result, chosen, fit);

  /// Asks again for the suggestions drawn under [id], as [editDirections]
  /// does; with no patch it redraws the result held, the candidate at
  /// [chosen] solid where it is given, asking nothing.
  Future<data_schema.SuggestionsResult> editSuggestions(
    String id, {
    data_schema.SuggestionsInput Function(data_schema.SuggestionsInput)? patch,
    int? chosen,
    CameraFit? fit,
  }) => _editAnalysis(_suggestions, id, patch, chosen, fit);

  /// Takes off every suggestion set, and cancels every query of one still
  /// out.
  void clearSuggestions() => _clearAnalyses(AnalysisKind.suggestions);

  /// Draws the areas reached within each range of an origin, asked for with
  /// [input], as [addDirections] draws and answers.
  Future<AnalysisHandle<data_schema.IsochronesResult>> addIsochrones(
    data_schema.IsochronesInput input, {
    CameraFit? fit,
  }) => _addAnalysis(_isochrones, null, input, null, 0, fit);

  /// Draws [result], isochrones handed over, asking nothing, as
  /// [addDirectionsResult] draws and answers.
  Future<AnalysisHandle<data_schema.IsochronesResult>> addIsochronesResult(
    data_schema.IsochronesResult result, {
    CameraFit? fit,
  }) => _addAnalysis(_isochrones, null, null, result, 0, fit);

  /// Asks again for the isochrones drawn under [id], as [editDirections]
  /// does.
  Future<data_schema.IsochronesResult> editIsochrones(
    String id, {
    data_schema.IsochronesInput Function(data_schema.IsochronesInput)? patch,
    CameraFit? fit,
  }) => _editAnalysis(_isochrones, id, patch, null, fit);

  /// Takes off every isochrone set, and cancels every query of one still
  /// out.
  void clearIsochrones() => _clearAnalyses(AnalysisKind.isochrones);

  /// Draws the places a search asked with [input] answers, each a point, a
  /// place that names no position drawing none, as [addDirections] draws and
  /// answers.
  Future<AnalysisHandle<data_schema.GeocodeResult>> addPlaces(
    data_schema.GeocodeInput input, {
    CameraFit? fit,
  }) => _addAnalysis(_places, null, input, null, 0, fit);

  /// Draws [result], places handed over, asking nothing, as
  /// [addDirectionsResult] draws and answers.
  Future<AnalysisHandle<data_schema.GeocodeResult>> addPlacesResult(
    data_schema.GeocodeResult result, {
    CameraFit? fit,
  }) => _addAnalysis(_places, null, null, result, 0, fit);

  /// Asks again for the places drawn under [id], as [editDirections] does.
  Future<data_schema.GeocodeResult> editPlaces(
    String id, {
    data_schema.GeocodeInput Function(data_schema.GeocodeInput)? patch,
    CameraFit? fit,
  }) => _editAnalysis(_places, id, patch, null, fit);

  /// Takes off every place search result, and cancels every query of one
  /// still out.
  void clearPlaces() => _clearAnalyses(AnalysisKind.places);

  /// Draws the costs between the locations of [input] as connectors between
  /// them, asking the client for them, or drawing [answered], a result the
  /// app already holds for that input, asking nothing, as [addDirections]
  /// draws and answers.
  Future<AnalysisHandle<data_schema.MatrixResult>> addMatrix(
    data_schema.MatrixInput input, {
    data_schema.MatrixResult? answered,
    CameraFit? fit,
  }) => _addAnalysis(_matrix, null, input, answered, 0, fit);

  /// Asks again for the matrix drawn under [id], as [editDirections] does.
  Future<data_schema.MatrixResult> editMatrix(
    String id, {
    data_schema.MatrixInput Function(data_schema.MatrixInput)? patch,
    CameraFit? fit,
  }) => _editAnalysis(_matrix, id, patch, null, fit);

  /// Takes off every matrix, and cancels every query of one still out.
  void clearMatrix() => _clearAnalyses(AnalysisKind.matrix);

  /// Draws the points of interest a query asked with [input] answers, in
  /// place of the ones drawn before, under the id [poisAnalysisId], and
  /// answers the result, as [addDirections] draws it.
  Future<data_schema.PoisResult> setPointsOfInterest(
    data_schema.PoisInput input, {
    CameraFit? fit,
  }) async =>
      (await _addAnalysis(_pois, poisAnalysisId, input, null, 0, fit)).result;

  /// Draws [result], points of interest handed over, in place of the ones
  /// drawn before, under the id [poisAnalysisId], asking nothing, and answers
  /// it, as [addDirectionsResult] draws one.
  Future<data_schema.PoisResult> setPointsOfInterestResult(
    data_schema.PoisResult result, {
    CameraFit? fit,
  }) async =>
      (await _addAnalysis(_pois, poisAnalysisId, null, result, 0, fit)).result;

  /// Asks again for the points of interest drawn, as [editDirections] does.
  Future<data_schema.PoisResult> editPointsOfInterest({
    data_schema.PoisInput Function(data_schema.PoisInput)? patch,
    CameraFit? fit,
  }) => _editAnalysis(_pois, poisAnalysisId, patch, null, fit);

  /// Takes off the points of interest drawn, and cancels their query while
  /// it is out.
  void clearPointsOfInterest() => removeAnalysis(poisAnalysisId);

  /// Takes off the Data API result drawn under [id], whatever its kind, and
  /// cancels its query while it is out, the call waiting on it completing
  /// with a [MapException] of kind [MapExceptionKind.cancelled]
  /// (`map.analysis.requests`).
  void removeAnalysis(String id) {
    if (_closed) return;
    _abortQuery(id);
    _analyses.remove(id);
    _unmount(ContentSlot.analysis(id));
  }

  /// Sets the lines an edit's magnet places a waypoint on, each a list of
  /// positions, such as the segments of the itinerary being edited; none
  /// turns the magnet off.
  void setActiveSegments(List<List<List<double>>> lines) {
    _report((state) => state.copyWith(activeSegments: lines));
  }

  /// Begins placing the waypoint [waypointId], already at [position] or not yet.
  ///
  /// An edit of that waypoint already begun goes on as it is; an edit of another
  /// is ended, and this one begins in its place. While it lasts, a tap on the
  /// map places the waypoint and a long press is taken too, each told to nobody.
  ///
  /// It throws a [MapException] of kind [MapExceptionKind.positionRefused] where
  /// [position] names no place a map draws.
  void beginWaypointEdit(String waypointId, {List<double>? position}) {
    if (_closed) return;
    if (_state.waypointEdit?.waypointId == waypointId) return;
    final placed = position == null ? null : _placeAt(position, waypointId);
    _report(
      (state) => state.copyWith(
        waypointEdit: WaypointEdit(waypointId: waypointId, position: placed),
      ),
    );
  }

  /// Places the waypoint being edited where a tap fell, [position], its
  /// longitude read within [-180, 180], as [projection] draws the map: on the
  /// nearest point of an active segment where that point is drawn within 40
  /// logical pixels of the tap, and at the tap otherwise (`map.edit.snap`).
  ///
  /// Where no waypoint is being edited, it does nothing.
  void placeWaypoint(List<double> position, ScreenProjection projection) {
    if (_closed) return;
    final editing = _state.waypointEdit;
    if (editing == null) return;
    final placed = _placeAt(position, editing.waypointId);
    final tapped = [wrapLongitude(placed[0]), placed[1]];
    final snap = snapToActiveSegments(
      tapped,
      _state.activeSegments,
      projection,
    );
    _report(
      (state) => state.copyWith(
        waypointEdit: WaypointEdit(
          waypointId: editing.waypointId,
          position: snap.position,
          isSnapped: snap.isSnapped,
        ),
      ),
    );
  }

  /// Ends the edit of the waypoint being placed, and answers it as it
  /// stands, or `null` where none was being edited.
  WaypointEdit? endWaypointEdit() {
    if (_closed) return null;
    final edit = _state.waypointEdit;
    if (edit == null) return null;
    _report((state) => state.copyWith(waypointEdit: null));
    return edit;
  }

  /// Makes the map inert (`map.engine.closed`): every later command does
  /// nothing, a drawing call draws nothing and answers `false`, a point query
  /// answers no feature, a projection no number, [locate] is refused, and the
  /// streams end, so nothing is told; [state] and [credits] read as the map
  /// ended, [loadLayers] answers the catalogue held, and [elevationAt], which
  /// reads through the client, still answers.
  ///
  /// Closing a closed map does nothing.
  @override
  void close() {
    if (_closed) return;
    _readoutAbort?.abort(
      const MapException(MapExceptionKind.closed, name: 'close'),
    );
    _readoutAbort = null;
    _organizationDeadline?.cancel();
    _organizationDeadline = null;
    _closed = true;
    _hovering = null;
    _shownMap = null;
    unawaited(_events.close());
    unawaited(_taps.close());
    unawaited(_states.close());
    unawaited(_shownMaps.close());
  }

  /// Answers the map's organization, read once per publishable key and Map
  /// Studio API origin through `postOrganizationLookup`, its client's key in
  /// the body and no credential sent, and shared by every map whose client
  /// holds that key and sends to that origin for as long as the process lives
  /// (`map.organization.read`): a read in flight is waited on rather than sent
  /// again, and an answer is kept, which [organization] then holds.
  ///
  /// `MapView` asks for it as it first draws the map, for the watermark alone;
  /// a host asks for it too.
  ///
  /// While the read is out, the map waits one attempt's time budget for it,
  /// the transport's own for `postOrganizationLookup`, 35 seconds unless the
  /// client names another: past it with no answer,
  /// [MapState.organizationRead] is [OrganizationRead.timedOut], and the map
  /// draws its watermark even while the read's further attempts go on, until
  /// a later answer says the organization holds white label, as Geo's
  /// `organizationWatermark` reads it. A read that fails, or reaches the
  /// transport's own time budget, is kept by nobody: it completes with what
  /// the client threw, and the next load reads again. A client holding no
  /// publishable key, a share token among them, reads nothing, and its load
  /// answers `null` and throws nothing, a closed map's included, as
  /// `sdk-swift`'s and `sdk-kotlin`'s do; its [organizationRead] is
  /// [OrganizationRead.noKey] from the map's making, and the map draws its
  /// watermark at once. A closed map reads nothing more: it answers the
  /// organization it held, and refuses with a [MapException] of kind
  /// [MapExceptionKind.closed] where its client holds a key and it held none,
  /// a load still waiting as it closed among them.
  Future<rest_schema.Organization?> loadOrganization() async {
    if (_organization case final held?) return held;
    // The key is read before the closed map is refused, as both native SDKs
    // order the two, so a client holding no key answers null however the map
    // stands.
    final key = _publishableKeyOf(_client);
    if (key == null) return null;
    if (_closed) {
      throw const MapException(
        MapExceptionKind.closed,
        name: 'loadOrganization',
      );
    }
    final rest_schema.Organization organization;
    _organizationDeadline ??= Timer(_client.organizationReadBudget, () {
      _organizationDeadline = null;
      if (_closed || _state.organizationRead != OrganizationRead.waiting) {
        return;
      }
      _report(
        (state) => state.copyWith(organizationRead: OrganizationRead.timedOut),
      );
    });
    try {
      organization = await OrganizationReads.read(_client, key);
    } on Object {
      _organizationDeadline?.cancel();
      _organizationDeadline = null;
      if (!_closed && _organization == null) {
        _report(
          (state) => state.copyWith(organizationRead: OrganizationRead.failed),
        );
      }
      rethrow;
    }
    _organizationDeadline?.cancel();
    _organizationDeadline = null;
    if (_organization case final held?) return held;
    if (_closed) {
      throw const MapException(
        MapExceptionKind.closed,
        name: 'loadOrganization',
      );
    }
    _organization = organization;
    _report(
      (state) => state.copyWith(
        organizationRead: OrganizationRead.answered,
        organization: organization,
      ),
    );
    return organization;
  }

  /// The organization the map's read answered, or `null` before it answers,
  /// where it fails, and where the client holds no publishable key
  /// (`map.organization.read`).
  rest_schema.Organization? get organization => _organization;

  /// Where the map's read of its organization stands, in the five states its
  /// watermark is drawn by, as [MapState.organizationRead] holds it
  /// (`map.organization.read`, Geo's `organizationWatermark`): waiting from the
  /// map's making until its first read answers, timed out once that read has
  /// gone one attempt's time budget with no answer, answered, failed, and no
  /// key from the making of a map whose client holds no publishable key.
  ///
  /// A host reads it to keep its own interface clear of the mark until the
  /// read answers white label, as the map's own controls, panels, readout and
  /// marker label do (Geo's `isWatermarkKeptClear`), the getter `sdk-swift`'s
  /// and `sdk-kotlin`'s engines publish too.
  OrganizationRead get organizationRead => _state.organizationRead;

  /// Where the view drawing the map laid it out last, in the window's logical
  /// pixels, and its safe area, or `null` while no view draws it: what a
  /// control stack laid over the map reads the map's safe area and the
  /// watermark's frame through, rather than its own box.
  @internal
  ShownMap? get shownMap => _shownMap;

  /// Each place the view drawing the map lays it out at, [shownMap], from the
  /// moment a listener begins, `null` once no view draws it; the stream ends
  /// at [close].
  @internal
  Stream<ShownMap?> get shownMapChanges => _shownMaps.stream;

  /// Records where the view drawing the map laid it out, [map], or `null` as
  /// the view lets the map go, telling [shownMapChanges] where it changed, as
  /// `sdk-swift`'s `MapEngine.shown(at:)` records it. A closed map records
  /// nothing.
  @internal
  void shown(ShownMap? map) {
    if (_closed || map == _shownMap) return;
    _shownMap = map;
    _shownMaps.add(map);
  }

  /// Opens the readout at [place], pressed at [point], in place of one
  /// already open, and reads the terrain there at the detail zoom.
  void _openReadout(List<double> point, List<double> place) {
    _readoutRequest += 1;
    final request = _readoutRequest;
    _readoutAbort?.abort(
      const MapException(MapExceptionKind.cancelled, name: 'readout'),
    );
    _readoutAbort = null;
    final zoom = _state.camera.zoom;
    // The band is the classic overlay's alone: a layer drawn above it whose
    // features state a `minValue` or a `maxValue` is none of its.
    final overlayLayers =
        _contentOf(ContentSlot.overlay)?.layerIds ?? const <String>[];
    // The overlay the band is read off is held with it, so the readout names
    // it whatever the map draws after; the moment beside it is the map's own,
    // `MapState.instant`, read as the card is drawn.
    final drawn = overlay;
    _report(
      (state) => state.copyWith(
        readout: _readoutAt(
          position: place,
          point: point,
          zoom: zoom,
          pois: _query(PointQuery.pois, point),
          zones: _query(PointQuery.zones, point),
          features: [
            for (final feature in _query(PointQuery.features, point))
              if (overlayLayers.contains(feature.layer)) feature,
          ],
          overlay: drawn,
          layersManifest: _layersManifest,
        ),
      ),
    );
    if (!(zoom >= readoutDetailZoom)) return;
    final abort = AbortSignal();
    _readoutAbort = abort;
    unawaited(_readTerrain(request, place, abort));
  }

  void _closeReadout() {
    if (_state.readout == null) return;
    _readoutRequest += 1;
    _readoutAbort?.abort(
      const MapException(MapExceptionKind.cancelled, name: 'readout'),
    );
    _readoutAbort = null;
    _report((state) => state.copyWith(readout: null));
  }

  /// Reads the elevation tiles the terrain at [place] needs, through the
  /// client's tile transport under the credential the map draws its base map
  /// with, the reads leaving in the order `elevationTilesAt` answers them, by
  /// `x` then `y`, and joins the terrain to the readout [request] opened once every
  /// one has answered; an answer for a readout since closed or replaced lands
  /// nowhere, and a tile that fails leaves the readout without terrain.
  Future<void> _readTerrain(
    int request,
    List<double> place,
    AbortSignal abort,
  ) async {
    final TerrainReading? terrain;
    try {
      final (source, template) = await _readElevationSource();
      if (request != _readoutRequest || _closed) return;
      final tiles = elevationTilesAt(place, source);
      if (tiles.isEmpty) return;
      final pixels = await Future.wait([
        for (final tile in tiles) _readElevationTile(tile, template, abort),
      ]);
      terrain = terrainFromElevationTiles(place, source, {
        for (var index = 0; index < tiles.length; index += 1)
          tiles[index]: pixels[index],
      });
    } on Object {
      // A tile, a TileJSON or a catalogue that fails leaves the readout
      // without terrain.
      return;
    }
    if (request != _readoutRequest || _closed) return;
    if (identical(_readoutAbort, abort)) _readoutAbort = null;
    final open = _state.readout;
    if (open == null || terrain == null) return;
    _report((state) => state.copyWith(readout: open.withTerrain(terrain)));
  }

  /// The elevation source the layers catalogue names, at its address
  /// `elevation.url`: its TileJSON's `encoding`, `maxzoom` and tile template,
  /// read through the client's tile transport, and the catalogue's
  /// `elevation.tile_size`.
  ///
  /// A source read for the catalogue held is kept, and a read that fails is
  /// kept by nobody.
  Future<(ElevationSource, String)> _readElevationSource() async {
    final catalogue = await loadLayers();
    if (_elevationSource case (
      final read,
      final source,
      final template,
    ) when identical(read, catalogue)) {
      return (source, template);
    }
    final answer = await _client.readMapAddress(
      Uri.parse(catalogue.elevation.url.toString()),
      operationId: 'getElevationTileJson',
    );
    final document = jsonDecode(utf8.decode(answer.bytes));
    if (document is! Map<String, Object?>) {
      throw const FormatException('The elevation TileJSON is no object.');
    }
    final encoding = document['encoding'];
    final maxZoom = document['maxzoom'];
    if (maxZoom is! num) {
      throw const FormatException('The elevation TileJSON states no maxzoom.');
    }
    final template = switch (document['tiles']) {
      [final String first, ...] => first,
      _ => throw const FormatException(
        'The elevation TileJSON states no tile template.',
      ),
    };
    final source = ElevationSource(
      encoding: encoding is String ? ElevationEncoding(encoding) : null,
      tileSize: catalogue.elevation.tile_size,
      zoom: maxZoom.toInt(),
    );
    _elevationSource = (catalogue, source, template);
    return (source, template);
  }

  /// The pixels of the elevation tile [tile], read at the tile template
  /// [template] the source's TileJSON states, `getElevationTile`, through the
  /// client's tile transport, and decoded by the surface's codec.
  Future<Uint8List> _readElevationTile(
    ElevationTile tile,
    String template,
    AbortSignal abort,
  ) async {
    final answer = await _client.readMapAddress(
      Uri.parse(
        template
            .replaceAll('{z}', '${tile.z}')
            .replaceAll('{x}', '${tile.x}')
            .replaceAll('{y}', '${tile.y}'),
      ),
      operationId: 'getElevationTile',
      signal: abort,
    );
    final surface = _surface;
    if (surface == null) throw StateError('No surface draws the map.');
    final pixels = await surface.decodeImage(answer.bytes);
    if (pixels == null) throw StateError('The elevation tile is no image.');
    return pixels;
  }

  /// Makes [surface] the one the map is drawn on, which the engine asks what
  /// only a renderer knows and hands its camera moves to.
  @internal
  void attach(MapSurface surface) {
    _surface = surface;
  }

  /// Lets go of [surface] where it is the one the map is drawn on.
  @internal
  void detach(MapSurface surface) {
    if (identical(_surface, surface)) _surface = null;
  }

  /// Hears that a gesture of the reader started moving the renderer's
  /// camera, which closes the readout as the move starts rather than once it
  /// comes to rest (`map.readout.open`).
  @internal
  void gestureMoveStarted() {
    if (_closed) return;
    _closeReadout();
  }

  /// Records where the renderer's camera came to rest after the reader moved
  /// it, so the state is the map as it is shown.
  @internal
  void cameraMoved(CameraPose camera) {
    // A camera move closes the readout, the reader's or the application's
    // (`map.readout.open`).
    if (_state.readout != null && camera != _state.camera) _closeReadout();
    _report((state) => state.copyWith(camera: camera));
  }

  /// Reads a tap at [point] of the canvas, where the renderer read
  /// [position]: while a waypoint is being placed it places it, through the
  /// surface's projection, and is told to nobody; otherwise it is told as a
  /// [MapEventTap], and again as a [MapEventFeatureTap] where it landed on features
  /// the map drew (`map.events.pointer`).
  @internal
  void tapped(List<double> point, List<double> position) {
    if (_closed) return;
    // A tap on the map closes the readout (`map.readout.open`).
    _closeReadout();
    if (_state.waypointEdit != null) {
      final surface = _surface;
      if (surface == null) return;
      try {
        placeWaypoint(position, surface.projection);
      } on MapException {
        // A tap that names no place leaves the waypoint where it was.
      }
      return;
    }
    final place = _within(position);
    if (place == null) return;
    final tap = MapTap(
      position: place,
      point: point,
      marker: _markerNear(point),
    );
    _tell(MapEventTap(tap));
    _taps.add(tap);
    final found = _query(PointQuery.features, point);
    if (found.isNotEmpty) {
      _tell(MapEventFeatureTap(position: place, features: found));
    }
  }

  /// Reads a long press, or a secondary click, at [point] of the canvas,
  /// where the renderer read [position]: it is told as a [MapEventLongTap],
  /// and to nobody while a waypoint is being placed, and opens the readout
  /// there, in place of one already open, unless the host turned the readout
  /// off (`map.readout.open`).
  @internal
  void longTapped(List<double> point, List<double> position) {
    if (_closed || _state.waypointEdit != null) return;
    final place = _within(position);
    if (place == null) return;
    _tell(
      MapEventLongTap(
        MapTap(position: place, point: point, marker: _markerNear(point)),
      ),
    );
    if (_isReadoutOn) _openReadout(point, place);
  }

  /// Records where a hovering pointer moved, [point] of the canvas, where
  /// the renderer read [position]; the next frame tells it
  /// (`map.events.feature-hover`).
  @internal
  void pointerMoved(List<double> point, List<double> position) {
    if (_closed) return;
    _hovering = (point, position);
  }

  /// Tells where a hovering pointer ended the frame, with the features of an
  /// itinerary's line and points under it, topmost first, once a frame at most.
  ///
  /// Nothing is asked of the renderer while nobody listens.
  @internal
  void frameDrawn() {
    if (_closed) return;
    final hovering = _hovering;
    if (hovering == null) return;
    _hovering = null;
    if (!_events.hasListener) return;
    final (point, position) = hovering;
    final place = _within(position);
    if (place == null) return;
    _tell(
      MapEventFeatureHover(
        position: place,
        features: _query(PointQuery.itineraries, point),
      ),
    );
  }

  /// Tells that a hovering pointer left the canvas at [point], where the
  /// renderer read [position], with no feature, dropping a hover still
  /// waiting on its frame.
  @internal
  void pointerLeft(List<double> point, List<double> position) {
    if (_closed) return;
    _hovering = null;
    final place = _within(position);
    if (place == null) return;
    _tell(MapEventFeatureHover(position: place, features: const []));
  }

  /// Tells a failure of one of the map's own requests, to [url] where the
  /// renderer reported one, carrying [status] where an answer carried one,
  /// from the source [source] where it was a tile's: a refusal of access,
  /// which stands until that source loads a tile or, naming no source, until
  /// the next style loads; or any other failure
  /// (`map.events.access-refused`).
  ///
  /// [superseded] says the request left under a credential the client no
  /// longer sends, a session token since replaced or a visitor's cookie since
  /// changed, which the renderer reads off each request. A 401 or a 403 of
  /// such a request refuses a credential the map has already given up: it is
  /// told to nobody, neither as a refusal nor as an error, and starts no
  /// standing and keeps none (`map.events.access-standing`). It answers
  /// whether the failure was such a refusal, so a renderer asks again for a
  /// style refused so; a 402 and every other failure are told as they are,
  /// whatever credential the request left with. [cause] is what failed where
  /// the renderer knows it, a read of the client's credential that threw for
  /// a request that never left for want of one, told as an error carrying it
  /// whatever [status] the request would have met.
  @internal
  bool requestFailed(
    String? url,
    int? status,
    String? source, {
    bool superseded = false,
    Object? cause,
  }) {
    if (cause != null) {
      if (!_closed) {
        _tell(MapEventFailure(url: url ?? '', status: null, cause: cause));
      }
      return false;
    }
    if (superseded && isCredentialRefusal(status)) return true;
    if (_closed) return false;
    final refused = accessRefusalStatus(status);
    if (refused == null) {
      _tell(MapEventFailure(url: url ?? '', status: status));
      return false;
    }
    _standing = accessStandingAfter(
      _standing,
      AccessAnswer.refused(source),
      _holdsSource,
    ).$1;
    _report((state) => state.copyWith(isAccessRequired: true));
    _tell(MapEventAccessRefused(status: refused, url: url ?? ''));
    return false;
  }

  /// Ends the refusal of access of [source], and of every source the style
  /// no longer holds (`map.events.access-standing`).
  @internal
  void tileLoaded(String source) {
    if (_closed) return;
    _answerAccess(AccessAnswer.tile(source));
  }

  /// Relabels the base map a style brought in, and ends every refusal of access
  /// naming no source, and those of the sources the style no longer holds.
  ///
  /// The base map asked for is the one shown from then on.
  ///
  /// The base map [styleFailed] gave back answers nothing as it loads: it
  /// ends no refusal, the refusal of the style that did not arrive among
  /// them, which stands until a base map the map asks for loads
  /// (`map.events.access-standing`).
  @internal
  void styleLoaded() {
    if (_closed) return;
    _shownStyle = _state.style;
    _shownTerrain = _state.terrain;
    _relabelled.clear();
    _relabelBaseMap();
    if (_isGivenBack) {
      _isGivenBack = false;
      return;
    }
    _answerAccess(AccessAnswer.style);
  }

  /// Gives the map back the base map shown, where the document of the one asked
  /// for did not arrive, its content drawn on it as it was
  /// (`map.basemap.replay`).
  ///
  /// The base map given back answers nothing as it loads ([styleLoaded]).
  @internal
  void styleFailed() {
    if (_closed) return;
    final shown = _state;
    if (shown.style == _shownStyle && shown.terrain == _shownTerrain) return;
    final style = _shownStyle;
    final terrain = _shownTerrain;
    final variant = _drawnVariant(style, terrain);
    _isGivenBack = true;
    _report(
      (state) => state.copyWith(
        style: style,
        terrain: terrain,
        terrainVariant: variant,
      ),
    );
  }

  /// Reads what [slot] draws through [read], as its latest request, and draws
  /// it where the request still owns the slot as the read answers, or regains
  /// it once the call that superseded it settles, answering what it read, or
  /// `null` where it drew nothing (`map.slots.latest-request`).
  ///
  /// A call whose [signal] aborts before it drew gives the slot back and
  /// completes with the signal's reason.
  Future<_SlotLoad?> _load(
    ContentSlot slot,
    AbortSignal? signal,
    Future<_SlotLoad> Function() read,
  ) async {
    signal?.throwIfAborted();
    final token = _slots.claim(slot);
    final _SlotLoad loaded;
    try {
      loaded = await read();
      // An answer that lands all the same, after the call was withdrawn, is
      // withdrawn with it.
      signal?.throwIfAborted();
    } on Object {
      if (signal != null && signal.isAborted) {
        _slots.giveBack(slot, token);
      } else {
        _slots.settle(token);
      }
      rethrow;
    }
    if (!_slots.owns(slot, token)) {
      final bool regained;
      try {
        regained = await _slots.regains(slot, token, signal);
      } on Object {
        _slots.giveBack(slot, token);
        rethrow;
      }
      if (!regained) {
        _slots.settle(token);
        return null;
      }
    }
    try {
      if (_closed) return null;
      _mount(loaded.specification, slot);
      return loaded;
    } finally {
      _slots.settle(token);
    }
  }

  /// Draws or clears [slot], whose content needs no id: switched on while it
  /// is drawn it reads nothing, and a read switched off, or superseded, while
  /// it was out draws nothing.
  Future<void> _toggle(
    ContentSlot slot,
    bool on,
    Future<tile_schema.TileSpecification> Function() read,
  ) async {
    if (_closed) return;
    if (!on) {
      _unmount(slot);
      return;
    }
    if (_contents.any((content) => content.slot == slot)) return;
    final token = _slots.take(slot);
    final specification = await read();
    if (!_slots.owns(slot, token) || _closed) return;
    _mount(specification, slot);
  }

  /// Finds the overlay of slug [slug] and of [kind] in the layers catalogue,
  /// read where the map holds none, holding [slot] meanwhile as a request a
  /// later one supersedes: `null` where a later request for the slot, or a
  /// clear, was made while the catalogue was read.
  Future<_FoundOverlay?> _overlay(
    String slug,
    OverlayKind kind,
    ContentSlot slot,
  ) async {
    if (_layersManifest case final held?) {
      return _FoundOverlay(_requireOverlay(slug, kind, held), held);
    }
    final token = _slots.claim(slot);
    final _FoundOverlay found;
    try {
      final catalogue = await loadLayers();
      found = _FoundOverlay(_requireOverlay(slug, kind, catalogue), catalogue);
    } on Object {
      _slots.giveBack(slot, token);
      rethrow;
    }
    final owns = _slots.owns(slot, token) && !_closed;
    _slots.settle(token);
    return owns ? found : null;
  }

  /// The addresses [found]'s sources are asked for at the instant pinned, by
  /// the id of each source the server stamps, and none with none pinned.
  Map<String, List<String>> _stampedTiles(_FoundOverlay found) {
    final instant = _instant;
    if (instant == null) return const {};
    return {
      for (final source in timestampedSources(
        found.catalogue,
        found.overlay.slug,
        instant,
      ))
        source.sourceId: source.tiles,
    };
  }

  /// The overlay of slug [slug] and of [kind] in [catalogue], refusing a slug
  /// the catalogue holds only as the other kind as
  /// [MapExceptionKind.kindMismatch], and one it does not hold as
  /// [MapExceptionKind.overlayNotFound].
  tile_schema.Overlay _requireOverlay(
    String slug,
    OverlayKind kind,
    tile_schema.Layers catalogue,
  ) {
    if (findOverlay(catalogue, slug, kind: kind) case final found?) {
      return found;
    }
    final other = kind == OverlayKind.classic
        ? OverlayKind.enrichment
        : OverlayKind.classic;
    if (findOverlay(catalogue, slug, kind: other) != null) {
      throw MapException(MapExceptionKind.kindMismatch, name: slug);
    }
    throw MapException(MapExceptionKind.overlayNotFound, name: slug);
  }

  /// Draws [overlay] as what [slot] holds, taking the slot for good, and
  /// eases the camera into the zooms it paints across.
  void _draw(
    tile_schema.Overlay overlay,
    ContentSlot slot, {
    Map<String, List<String>> tiles = const {},
  }) {
    _slots.take(slot);
    _mount(
      tile_schema.TileSpecification(sources: overlay.sources),
      slot,
      tiles: tiles,
    );
    if (paintZoomRange(overlay.sources) case final window?) {
      easeIntoZoomRange(window);
    }
  }

  /// Draws [specification] as what [slot] holds, in place of what it held,
  /// which keeps its place among the map's contents and the app's word on its
  /// layers: every source, then every layer at the rank its source layer
  /// declares, a layer the app hid born hidden, then the restricted stretches
  /// of each source that draws an itinerary line.
  ///
  /// Every source is read before anything is drawn, so a specification refused
  /// for one of them draws none of the others. A source [tiles] names by its id
  /// is drawn from the addresses it holds for it in place of its own.
  void _mount(
    tile_schema.TileSpecification specification,
    ContentSlot slot, {
    Map<String, List<String>> tiles = const {},
  }) {
    final sources = [
      for (final source in specification.sources)
        switch (tiles[source.id]) {
          final stamped? => MapSource.fromTile(source).withTiles(stamped),
          null => MapSource.fromTile(source),
        },
    ];
    final before = _contentOf(slot);
    if (before != null) {
      for (final id in [...before.layerIds, ...before.restrictionLayerIds]) {
        _registry.remove(id);
      }
    }
    final layerIds = <String>[];
    for (final source in specification.sources) {
      for (final layer in source.layers) {
        final drawn = MapLayer.fromTile(
          layer,
          source: source.id,
          ranks: paint.layerRanks,
        );
        _registry.add(
          _isHidden(drawn.id) ? drawn.withVisibility(_hidden) : drawn,
        );
        layerIds.add(drawn.id);
      }
    }
    final restrictionLayerIds = <String>[];
    for (final source in specification.sources) {
      for (final drawn in roadAccessLayersOf(
        source,
        isShown: _accessRestrictionsVisible,
      )) {
        _registry.add(
          _isHidden(drawn.id) ? drawn.withVisibility(_hidden) : drawn,
        );
        restrictionLayerIds.add(drawn.id);
      }
    }
    _record(
      MapContent(
        slot,
        sourceIds: [for (final source in sources) source.id],
        layerIds: layerIds,
        restrictionLayerIds: restrictionLayerIds,
      ),
    );
    final gone = [
      for (final id in before?.sourceIds ?? const <String>[])
        if (!sources.any((source) => source.id == id)) id,
    ];
    final layers = _registry.layers;
    _report((state) {
      var held = [
        for (final source in state.sources)
          if (!gone.contains(source.id)) source,
      ];
      for (final source in sources) {
        held = _withSource(held, source);
      }
      return state.copyWith(sources: held, layers: layers);
    });
  }

  /// Takes off what [slot] holds, and forgets the app's word on its layers, as
  /// the slot is cleared for good: a read still out for it draws nothing once
  /// it lands.
  ///
  /// A source another slot still draws stays.
  void _unmount(ContentSlot slot) {
    if (_closed) return;
    _slots.release(slot);
    final index = _contents.indexWhere((content) => content.slot == slot);
    if (index < 0) return;
    final content = _contents.removeAt(index);
    final ids = [...content.layerIds, ...content.restrictionLayerIds];
    for (final id in ids) {
      _registry.remove(id);
    }
    _hiddenLayerIds.removeWhere(ids.contains);
    final kept = [for (final held in _contents) ...held.sourceIds];
    final gone = [
      for (final id in content.sourceIds)
        if (!kept.contains(id)) id,
    ];
    final layers = _registry.layers;
    _report(
      (state) => state.copyWith(
        sources: [
          for (final source in state.sources)
            if (!gone.contains(source.id)) source,
        ],
        layers: layers,
      ),
    );
  }

  /// What [slot] draws, or `null` where it draws nothing.
  MapContent? _contentOf(ContentSlot slot) {
    for (final content in _contents) {
      if (content.slot == slot) return content;
    }
    return null;
  }

  /// Records [content] as what its slot draws, in the slot's place among the
  /// contents, or after them.
  void _record(MapContent content) {
    final index = _contents.indexWhere((held) => held.slot == content.slot);
    if (index < 0) {
      _contents.add(content);
    } else {
      _contents[index] = content;
    }
  }

  /// Records the app's word on the layer of id [id] and writes it onto the
  /// layer where it is drawn, a restricted stretch drawn only while the
  /// stretches are shown too.
  void _writeVisibility(String id, {required bool visible}) {
    _hiddenLayerIds.remove(id);
    if (!visible) _hiddenLayerIds.add(id);
    final layer = _registry.layer(id);
    if (layer == null) return;
    final isStretch = _contents.any(
      (content) => content.restrictionLayerIds.contains(id),
    );
    final shown = visible && (!isStretch || _accessRestrictionsVisible);
    _registry.replace(id, layer.withVisibility(shown ? _visible : _hidden));
  }

  /// Whether the app hid the layer of id [id].
  bool _isHidden(String id) => _hiddenLayerIds.contains(id);

  /// Waits on the catalogue read another load sent.
  Future<tile_schema.Layers> _waitForLayers() {
    final waiter = Completer<tile_schema.Layers>();
    _manifestWaiters.add(waiter);
    return waiter.future;
  }

  /// Reads the layers catalogue for the studio scope named, and answers it to
  /// the load asking and every load waiting on the read; a read that lands
  /// after the scope moved is another scope's, and every load waiting on it
  /// is answered the current scope's catalogue instead.
  Future<tile_schema.Layers> _readLayers() async {
    while (true) {
      final read = _manifestReads;
      _manifestReads += 1;
      _manifestRead = read;
      final scope = _layersOrganization;
      tile_schema.Layers? answer;
      Object? failure;
      StackTrace? trace;
      try {
        answer = (await _client.tiles.getTileLayers(
          query: tile_schema.GetTileLayersQuery(organization_id: scope),
        )).data;
      } on Object catch (error, stack) {
        failure = error;
        trace = stack;
      }
      if (_manifestRead == read) {
        _manifestRead = null;
        final waiting = [..._manifestWaiters];
        _manifestWaiters.clear();
        if (answer == null) {
          final error = failure ?? StateError('the catalogue read failed');
          for (final waiter in waiting) {
            waiter.completeError(error, trace);
          }
          Error.throwWithStackTrace(error, trace ?? StackTrace.current);
        }
        _layersManifest = answer;
        _tell(MapEventLayersChange(answer));
        for (final waiter in waiting) {
          waiter.complete(answer);
        }
        return answer;
      }
      // The scope moved while this read was out: the current scope's
      // catalogue answers, held, still being read, or read now.
      if (_layersManifest case final held?) return held;
      if (_manifestRead != null) return _waitForLayers();
    }
  }

  /// Draws a Data API result of [spec]'s kind under an id of its own, or
  /// [fixed], the result [answered] where one is handed over, else the answer
  /// of its query asked with [input], and answers the id and the result.
  ///
  /// The fit is read before anything is asked. A request a removal, a clear or
  /// a later request superseded draws and records nothing, and a closed map
  /// still answers the query, drawing and recording nothing.
  Future<AnalysisHandle<A>> _addAnalysis<I extends Object, A extends Object>(
    _AnalysisSpec<I, A> spec,
    String? fixed,
    I? input,
    A? answered,
    int chosen,
    CameraFit? fit,
  ) async {
    final framing = _closed || fit == null ? null : readCameraFit(fit);
    final id = fixed ?? 'analysis:${spec.kind.id}:${_analysisCount++}';
    final slot = ContentSlot.analysis(id);
    final token = _closed ? null : _slots.take(slot);
    final A answer;
    try {
      if (answered != null) {
        answer = answered;
      } else if (input != null) {
        answer = await _runQuery(
          id,
          (options) => spec.query(_client, input, options),
        );
      } else {
        throw MapException(MapExceptionKind.noInput, name: id);
      }
    } on Object {
      // A request that draws nothing gives its slot up, unless a result is
      // drawn under the id.
      if (token != null &&
          _slots.owns(slot, token) &&
          !_closed &&
          !_analyses.containsKey(id)) {
        _slots.release(slot);
      }
      rethrow;
    }
    if (token == null || !_slots.owns(slot, token) || _closed) {
      return AnalysisHandle(id: id, result: answer);
    }
    _analyses[id] = HeldAnalysis(
      kind: spec.kind,
      input: input,
      result: answer,
      chosen: chosen,
      fit: fit,
    );
    _drawAnalysis(spec.kind, id, spec.features(answer, input, chosen), framing);
    return AnalysisHandle(id: id, result: answer);
  }

  /// Asks again for the result of [spec]'s kind drawn under [id], with
  /// [patch] applied to the input it was asked with, or, with no patch,
  /// redraws the result held under the options the call states merged onto
  /// the held ones, asking nothing (`map.analysis.edit`).
  Future<A> _editAnalysis<I extends Object, A extends Object>(
    _AnalysisSpec<I, A> spec,
    String id,
    I Function(I)? patch,
    int? chosen,
    CameraFit? fit,
  ) async {
    final holding = _analyses[id];
    if (holding == null) {
      throw MapException(MapExceptionKind.analysisNotFound, name: id);
    }
    final held = holding.result;
    if (holding.kind != spec.kind || held is! A) {
      throw MapException(MapExceptionKind.kindMismatch, name: id);
    }
    if (!_closed && fit != null) readCameraFit(fit);
    final heldInput = holding.input;
    final input = heldInput is I ? heldInput : null;
    if (patch == null) {
      if (_closed) return held;
      final restyled = holding.withOptions(chosen: chosen, fit: fit);
      _analyses[id] = restyled;
      _drawAnalysis(
        spec.kind,
        id,
        spec.features(held, input, restyled.chosen),
        restyled.fit,
      );
      return held;
    }
    if (input == null) throw MapException(MapExceptionKind.noInput, name: id);
    final asked = patch(input);
    final slot = ContentSlot.analysis(id);
    final token = _closed ? null : _slots.take(slot);
    final answer = await _runQuery(
      id,
      (options) => spec.query(_client, asked, options),
    );
    final current = _analyses[id];
    if (token == null ||
        !_slots.owns(slot, token) ||
        _closed ||
        current == null) {
      return answer;
    }
    final next = HeldAnalysis(
      kind: spec.kind,
      input: asked,
      result: answer,
      chosen: chosen ?? current.chosen,
      fit: fit ?? current.fit,
    );
    _analyses[id] = next;
    _drawAnalysis(
      spec.kind,
      id,
      spec.features(answer, asked, next.chosen),
      next.fit,
    );
    return answer;
  }

  /// Runs [query] for the result [id], cancelling the query that result had
  /// out, and completes with a [MapException] of kind [MapExceptionKind.cancelled]
  /// where a later run, a removal or a clear cancels it in turn.
  Future<A> _runQuery<A>(
    String id,
    Future<A> Function(RequestOptions) query,
  ) async {
    if (_closed) return query(const RequestOptions());
    _abortQuery(id);
    final abort = AbortSignal();
    _queryAborts.add((id, abort));
    try {
      return await query(RequestOptions(signal: abort));
    } finally {
      _queryAborts.removeWhere((held) => identical(held.$2, abort));
    }
  }

  /// Cancels the query out for the result [id], where one is.
  void _abortQuery(String id) {
    final pulled = [
      for (final (held, abort) in _queryAborts)
        if (held == id) abort,
    ];
    _queryAborts.removeWhere((held) => held.$1 == id);
    for (final abort in pulled) {
      abort.abort(MapException(MapExceptionKind.cancelled, name: id));
    }
  }

  /// Takes off every result of [kind], those whose first query is still out
  /// included, and cancels every query of them still out.
  void _clearAnalyses(AnalysisKind kind) {
    if (_closed) return;
    final prefix = 'analysis:${kind.id}:';
    final ids = [
      for (final entry in _analyses.entries)
        if (entry.value.kind == kind) entry.key,
    ];
    for (final slot in _slots.requestedSlots) {
      if (slot.kind == const ContentSlot.analysis('').kind &&
          slot.name.startsWith(prefix) &&
          !ids.contains(slot.name)) {
        ids.add(slot.name);
      }
    }
    ids.forEach(removeAnalysis);
  }

  /// Draws [features], a result of [kind], from the source `mountaya-` then
  /// [id], at its kind's rank, and frames what it draws where [fit] is
  /// given.
  void _drawAnalysis(
    AnalysisKind kind,
    String id,
    GeoJsonFeatureCollection features,
    CameraFit? fit,
  ) {
    final sourceId = 'mountaya-$id';
    _mountGeoJson(
      features,
      sourceId,
      analysisLayers(kind, sourceId, paint),
      ContentSlot.analysis(id),
    );
    if (fit == null) return;
    final CameraFit framing;
    try {
      framing = readCameraFit(fit);
    } on MapException {
      return;
    }
    final bounds = boundsOf([
      for (final feature in features.features) ?feature.geometry,
    ]);
    if (bounds != null) _frameBox(bounds, framing);
  }

  /// Records what a geometry slot holds and draws it, or takes the slot down
  /// where it holds no geometry (`map.geometry.slots`,
  /// `map.geometry.layers`).
  void _write(SlotGeometry holding, GeometrySlot slot) {
    if (_closed) return;
    _geometrySlots[slot] = holding;
    final geometry = holding.geometry;
    if (geometry == null) {
      _unmount(ContentSlot.geometry(slot));
      return;
    }
    _mountGeoJson(
      GeoJsonFeatureCollection([
        GeoJsonFeature(geometry: geometry, properties: const {}),
      ]),
      slot.sourceId,
      geometrySlotLayers(slot, holding.color, paint),
      ContentSlot.geometry(slot),
    );
  }

  /// Draws [features] from the GeoJSON source [sourceId] through [layers],
  /// each at its rank, as what [slot] holds: a slot drawn already takes the
  /// new features in place, and a layer it no longer lists comes off.
  void _mountGeoJson(
    GeoJsonFeatureCollection features,
    String sourceId,
    List<MapLayer> layers,
    ContentSlot slot,
  ) {
    if (_contentOf(slot) case final before?) {
      for (final id in before.layerIds) {
        if (!layers.any((layer) => layer.id == id)) _registry.remove(id);
      }
    }
    for (final layer in layers) {
      _registry.add(
        _isHidden(layer.id) ? layer.withVisibility(_hidden) : layer,
      );
    }
    _record(
      MapContent(
        slot,
        sourceIds: [sourceId],
        layerIds: [for (final layer in layers) layer.id],
      ),
    );
    final source = MapSource.geoJson(id: sourceId, data: features);
    final drawn = _registry.layers;
    _report(
      (state) => state.copyWith(
        sources: _withSource(state.sources, source),
        layers: drawn,
      ),
    );
  }

  /// The variant the map draws terrains in, with the base map at [style] and
  /// the catalogue's terrain [terrain].
  tile_schema.TerrainVariant _drawnVariant(Uri? style, String? terrain) {
    if (terrain != null) {
      for (final listed
          in _layersManifest?.terrains ?? const <tile_schema.Terrain>[]) {
        if (listed.slug == terrain) {
          return terrainVariantOfStyle(listed, style) ?? _terrainVariantAsked;
        }
      }
    }
    return _terrainVariantAsked;
  }

  /// Hands the surface a camera move once it is read, the state holding
  /// where it lands.
  void _move(CameraTarget target, CameraMotion motion) {
    if (_closed) return;
    // A camera move closes the readout, the application's as the reader's
    // (`map.readout.open`).
    _closeReadout();
    final read = readCameraTarget(target);
    _report(
      (state) => state.copyWith(
        camera: _held(read.appliedTo(state.camera), state.zoomBounds),
      ),
    );
    _surface?.move(read, motion);
  }

  /// Fits the camera to [bounds] as a box is read, where it is four finite
  /// numbers, on the surface's canvas.
  void _frameBox(List<double> bounds, CameraFit fit) {
    final box = normalizeBoundingBox(bounds);
    if (box.every((edge) => edge.isFinite)) _frame(box, fit);
  }

  /// Fits the camera to [box], a box in canonical form, on the surface's
  /// canvas.
  void _frame(List<double> box, CameraFit fit) {
    if (_closed) return;
    final camera = _surface?.frame(box, fit, _state.zoomBounds);
    if (camera == null) return;
    _closeReadout();
    _report((state) => state.copyWith(camera: camera));
  }

  /// Eases the camera as a control asks, at the move's own pace, at once
  /// where the reader turned animations off, handing the renderer the members
  /// that move so it keeps every other.
  void _controlMove(ControlMove move) {
    if (_closed) return;
    _closeReadout();
    final target = controlMoveTarget(_state.camera, _state.zoomBounds, move);
    _report((state) => state.copyWith(camera: target));
    final pace = switch (move) {
      ControlMove.resetNorth => _northReset,
      ControlMove.zoomIn || ControlMove.zoomOut => _zoomEase,
    };
    final motion = reducesMotion ? CameraMotion.jump : CameraMotion.ease(pace);
    switch (move) {
      case ControlMove.resetNorth:
        _surface?.move(const CameraTarget(bearing: 0, pitch: 0), motion);
      case ControlMove.zoomIn || ControlMove.zoomOut:
        _surface?.move(CameraTarget(zoom: target.zoom), motion);
    }
  }

  /// Asks the surface what a point [query] reads at [point], over the layers
  /// `queryLayerIds` names.
  List<QueriedFeature> _query(PointQuery query, List<double> point) {
    if (_closed) return const [];
    final surface = _surface;
    if (surface == null) return const [];
    final layers = queryLayerIds(
      query,
      _registry.placement,
      surface.holdsLayer,
    );
    if (layers == null) return const [];
    return surface.renderedFeatures(point, layers);
  }

  /// The id of the topmost marker drawn within reach of [point], through the
  /// surface's projection, or `null`.
  String? _markerNear(List<double> point) {
    final projection = _surface?.projection;
    if (projection == null || point.length < 2) return null;
    const reach = _markerRadius * _markerRadius;
    for (final marker in _state.markers.reversed) {
      final drawn = projection.point(marker.position);
      if (drawn.length < 2) continue;
      final across = drawn[0] - point[0];
      final down = drawn[1] - point[1];
      if (across * across + down * down <= reach) return marker.id;
    }
    return null;
  }

  /// Labels every symbol layer of the base map the surface draws in the
  /// state's language, and puts back a label it rewrote before where the
  /// language leaves it as written; a layer the map placed is never
  /// relabelled.
  void _relabelBaseMap() {
    final surface = _surface;
    if (surface == null) return;
    final labels = relabelledBaseLabels(
      surface.symbolLabels,
      (id) => _registry.layer(id) != null,
      _state.labelLanguage,
    );
    for (final (id, label) in labels) {
      if (label != null) {
        surface.relabel(id, label);
        if (!_relabelled.contains(id)) _relabelled.add(id);
      } else if (_relabelled.contains(id)) {
        surface.relabel(id, null);
        _relabelled.remove(id);
      }
    }
  }

  /// Hears an answer a refusal of access ends on, and tells the end of the
  /// last one.
  void _answerAccess(AccessAnswer answer) {
    final (after, restored) = accessStandingAfter(
      _standing,
      answer,
      _holdsSource,
    );
    _standing = after;
    _report((state) => state.copyWith(isAccessRequired: !after.isEmpty));
    if (restored) _tell(const MapEventAccessRestored());
  }

  /// Whether the surface's style holds the source [id], which none does
  /// without a surface.
  bool _holdsSource(String id) => _surface?.holdsSource(id) ?? false;

  /// The floor and the default ceiling of the renderer that draws the map:
  /// the surface's, else MapLibre Native's.
  ZoomBounds get _rendererZoomLimits =>
      _surface?.zoomLimits ??
      const ZoomBounds(minZoom: nativeZoomFloor, maxZoom: nativeZoomCeiling);

  /// Hands [event] to every listener of [events], in order.
  void _tell(MapEvent event) {
    if (_closed) return;
    _events.add(event);
  }

  /// Applies [change] to the state held and reports the new state where it
  /// differs, where the engine is not closed.
  void _report(MapState Function(MapState state) change) {
    if (_closed) return;
    final next = change(_state);
    if (next == _state) return;
    _state = next;
    _states.add(next);
  }
}

/// A terrain a [MapEngine.setTerrain] asked for: the base-map [request] it
/// made, and the [slug], `null` for the catalogue's first.
final class _TerrainAsk {
  const _TerrainAsk(this.request, this.slug);

  final int request;
  final String? slug;
}

/// An [overlay] of the layers catalogue and the [catalogue] it was found in,
/// which a pin stamps it through.
final class _FoundOverlay {
  const _FoundOverlay(this.overlay, this.catalogue);

  final tile_schema.Overlay overlay;
  final tile_schema.Layers catalogue;
}

/// What a slot's read answered: the [specification] it draws, and the box a
/// fit frames once it drew, where one was read.
final class _SlotLoad {
  const _SlotLoad(this.specification, [this.bounds]);

  final tile_schema.TileSpecification specification;
  final List<double>? bounds;
}

/// How a kind of Data API result is asked for and drawn: the [kind], the
/// client's [query] that answers it, and the [features] an answer draws.
final class _AnalysisSpec<I extends Object, A extends Object> {
  const _AnalysisSpec(this.kind, this.query, this.features);

  final AnalysisKind kind;
  final Future<A> Function(Mountaya client, I input, RequestOptions options)
  query;
  final GeoJsonFeatureCollection Function(A answer, I? input, int chosen)
  features;
}

final _AnalysisSpec<data_schema.DirectionsInput, data_schema.DirectionsResult>
_directions = _AnalysisSpec(
  AnalysisKind.directions,
  (client, input, options) =>
      client.data.directions(input: input, options: options),
  (answer, _, _) => directionsGeoJson(answer),
);

final _AnalysisSpec<data_schema.SuggestionsInput, data_schema.SuggestionsResult>
_suggestions = _AnalysisSpec(
  AnalysisKind.suggestions,
  (client, input, options) =>
      client.data.suggestions(input: input, options: options),
  (answer, _, chosen) => suggestionsGeoJson(answer, chosen: chosen),
);

final _AnalysisSpec<data_schema.IsochronesInput, data_schema.IsochronesResult>
_isochrones = _AnalysisSpec(
  AnalysisKind.isochrones,
  (client, input, options) =>
      client.data.isochrones(input: input, options: options),
  (answer, _, _) => isochronesGeoJson(answer),
);

final _AnalysisSpec<data_schema.GeocodeInput, data_schema.GeocodeResult>
_places = _AnalysisSpec(
  AnalysisKind.places,
  (client, input, options) =>
      client.data.geocode(input: input, options: options),
  (answer, _, _) => _drawable(placesGeoJson(answer)),
);

final _AnalysisSpec<data_schema.MatrixInput, data_schema.MatrixResult> _matrix =
    _AnalysisSpec(
      AnalysisKind.matrix,
      (client, input, options) =>
          client.data.matrix(input: input, options: options),
      (answer, input, _) => input == null
          ? GeoJsonFeatureCollection(const [])
          : _drawable(matrixGeoJson(input, answer)),
    );

final _AnalysisSpec<data_schema.PoisInput, data_schema.PoisResult> _pois =
    _AnalysisSpec(
      AnalysisKind.pois,
      (client, input, options) =>
          client.data.pois(input: input, options: options),
      (answer, _, _) => _drawable(poisGeoJson(answer)),
    );

/// The features of [collection] that have a geometry to draw.
GeoJsonFeatureCollection _drawable(GeoJsonFeatureCollection collection) =>
    GeoJsonFeatureCollection([
      for (final feature in collection.features)
        if (feature.geometry != null) feature,
    ]);

/// The members a [patch] states, or `null` for no patch.
Map<String, Object?>? _statedOf(MapPatch? patch) =>
    patch == null ? null : statedMembers(patch);

/// [camera] with its zoom brought within [range], a zoom that is no number
/// left as it is.
CameraPose _held(CameraPose camera, ZoomBounds range) {
  if (camera.zoom < range.minZoom) {
    return CameraPose(
      center: camera.center,
      zoom: range.minZoom,
      pitch: camera.pitch,
      bearing: camera.bearing,
    );
  }
  if (camera.zoom > range.maxZoom) {
    return CameraPose(
      center: camera.center,
      zoom: range.maxZoom,
      pitch: camera.pitch,
      bearing: camera.bearing,
    );
  }
  return camera;
}

/// A position a gesture was read at, its longitude brought within
/// [-180, 180] only where it lies past that range, or `null` where it is not
/// two numbers.
List<double>? _within(List<double> position) => position.length < 2
    ? null
    : [wrapLongitudePastRange(position[0]), position[1]];

/// Whether [layer] draws at [zoom]: within its zoom window, where it has one,
/// and not hidden.
bool _draws(MapLayer layer, double zoom) {
  if (layer.isHidden) return false;
  final window = layer.zoom;
  if (window == null) return true;
  return zoom >= window.minZoom && zoom < window.maxZoom;
}

/// [position] read as `[longitude, latitude]`, a marker's or a waypoint's of
/// id [id], an altitude after them ignored, or a refusal where it names no
/// place a map draws (`map.marker.lifecycle`).
List<double> _placeAt(List<double> position, String id) {
  if (position.length < 2 ||
      position.length > 3 ||
      !position[0].isFinite ||
      !position[1].isFinite ||
      position[1] < -90 ||
      position[1] > 90) {
    throw MapException(MapExceptionKind.positionRefused, name: id);
  }
  return [position[0], position[1]];
}

/// [sources] with [source] in the place of the one of its id, or added after
/// them.
List<MapSource> _withSource(List<MapSource> sources, MapSource source) {
  final place = sources.indexWhere((held) => held.id == source.id);
  if (place < 0) return [...sources, source];
  return [...sources]..[place] = source;
}

/// The language a map labels in: the one the app named, else the client's, else
/// the device's, each read as a label language is, as both native SDKs choose
/// it.
///
/// The device's is read only where neither names one.
rest_schema.Language _labelLanguageOf(
  rest_schema.Language? given,
  Mountaya client,
) => labelLanguage(given ?? client.language ?? deviceLanguage());

/// The publishable key [client] holds, or `null` where it holds none: a share
/// token, which names no organization to read.
String? _publishableKeyOf(Mountaya client) => switch (client.credential) {
  PublishableCredential(:final key) => key,
  _ => null,
};

/// The readout a press opens at [position], pressed at [point] with the camera
/// at [zoom] (`map.readout.open`), stating what the map drew there: the topmost
/// of [pois], its `name` and the category its tile states, its OpenMapTiles
/// `subclass`, else its `class`; the topmost of [zones], its `name`,
/// `description`, `level` and the bounds of its window, `start_at` and `end_at`
/// in Unix seconds; and the band of the first of [features], the classic
/// overlay's drawn there, stating a `minValue` or a `maxValue`, as its vector
/// features do.
///
/// The band is held with what it was read under: the classic [overlay] drawn
/// and the [layersManifest] that names it. The moment beside it is the map's
/// instant as the card is drawn, never held here. A property of no text reads
/// as the empty text, and a bound of no number as none.
MapReadout _readoutAt({
  required List<double> position,
  required List<double> point,
  required double zoom,
  List<QueriedFeature> pois = const [],
  List<QueriedFeature> zones = const [],
  List<QueriedFeature> features = const [],
  String? overlay,
  tile_schema.Layers? layersManifest,
}) {
  final poi = pois.isEmpty ? null : pois.first.properties;
  final zone = zones.isEmpty ? null : zones.first.properties;
  Map<String, Object?>? band;
  for (final feature in features) {
    final properties = feature.properties;
    if (properties['minValue'] is num || properties['maxValue'] is num) {
      band = properties;
      break;
    }
  }
  return MapReadout(
    position: position,
    point: point,
    zoom: zoom,
    poi: poi == null
        ? null
        : ReadoutPoi(
            name: _text(poi['name']),
            category: _text(poi['subclass']).isNotEmpty
                ? _text(poi['subclass'])
                : _text(poi['class']),
          ),
    zone: zone == null
        ? null
        : ReadoutZone(
            name: _text(zone['name']),
            description: _text(zone['description']),
            level: rest_schema.ZoneLevel(_text(zone['level'])),
            startAt: _seconds(zone['start_at']),
            endAt: _seconds(zone['end_at']),
          ),
    bandMin: _number(band?['minValue']),
    bandMax: _number(band?['maxValue']),
    overlay: overlay,
    layersManifest: layersManifest,
  );
}

String _text(Object? value) => value is String ? value : '';

double? _number(Object? value) => value is num ? value.toDouble() : null;

/// A bound of a zone's window, in whole Unix seconds, read only from a JSON
/// number and cut to the second toward zero, as `sdk-kotlin` reads it: a bound
/// written as text, or a number that is not finite, is none.
int? _seconds(Object? value) =>
    value is num && value.isFinite ? value.truncate() : null;
