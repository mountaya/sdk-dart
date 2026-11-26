import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui show ImageByteFormat, instantiateImageCodec;
import 'dart:ui' show Color, Size;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:maplibre_gl/maplibre_gl.dart'
    show
        BackgroundLayerProperties,
        CameraPosition,
        CameraUpdate,
        CircleLayerProperties,
        FillExtrusionLayerProperties,
        FillLayerProperties,
        GeojsonSourceProperties,
        HeatmapLayerProperties,
        HillshadeLayerProperties,
        LatLng,
        LayerProperties,
        LineLayerProperties,
        MapLibreMapController,
        RasterDemSourceProperties,
        RasterLayerProperties,
        RasterSourceProperties,
        SymbolLayerProperties,
        VectorSourceProperties;
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        CameraPose,
        ElementTokens,
        HexColor,
        PixelPadding,
        ThemeScheme,
        ZoomBounds,
        cameraForBounds,
        themeTokenValue;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import '../../edit/contracts/screen_projection.dart';
import '../../map/contracts/camera_fit.dart';
import '../../map/contracts/camera_motion.dart';
import '../../map/contracts/camera_motion_kind.dart';
import '../../map/contracts/camera_target.dart';
import '../../map/contracts/credited_source.dart';
import '../../map/contracts/map_layer.dart';
import '../../map/contracts/map_marker.dart';
import '../../map/contracts/map_source.dart';
import '../../map/contracts/map_source_kind.dart';
import '../../map/contracts/map_state.dart';
import '../../map/contracts/map_surface.dart';
import '../../map/contracts/point_query.dart';
import '../../map/contracts/queried_feature.dart';
import '../../map/contracts/symbol_label.dart';
import '../../map/engines/map_engine.dart';
import '../../map/rules/access_refusal_status.dart';
import '../../map/rules/describe_marker_pin.dart';
import '../../seams/contracts/request_answer.dart';
import '../../seams/engines/map_request_hook.dart';
import '../rules/map_libre_projection.dart';
import '../rules/token_color.dart';
import 'request_rules_engine.dart';
import 'style_images_engine.dart';

/// The style a map is first built on, before its request rules are set: no
/// source, so nothing is fetched without the credential.
const String emptyMapStyle = '{"version":8,"sources":{},"layers":[]}';

/// The opening of every source, layer and image id the renderer adds for
/// itself, which no layer of the engine's takes.
const String _ownPrefix = 'mountaya-renderer-';

/// The source and the layer the markers are drawn from and in.
const String _markersId = '${_ownPrefix}markers';

/// The source and the layer the waypoint being placed is drawn from and in.
const String _editId = '${_ownPrefix}waypoint-edit';

/// How long an ease takes where its caller states no time, MapLibre GL JS's
/// own half second.
const Duration _easeTime = Duration(milliseconds: 500);

/// The radius of the disc the waypoint being placed is drawn as, its ring
/// included, in logical pixels.
const double _editRadius = 7;

/// The width of the ring of the waypoint being placed, in logical pixels.
const double _editRing = 3;

/// The lowest and highest zoom `maplibre_gl` takes for a layer's zoom range.
const double _layerZoomCeiling = 24;

/// The layer types a query of the features MapLibre drew can answer: a
/// raster, a hillshade or a background draws no feature, so none is asked.
const Set<String> _featureLayerTypes = {
  'line',
  'fill',
  'circle',
  'symbol',
  'fill-extrusion',
  'heatmap',
};

/// How long the map waits after the last tile of a source a symbol layer
/// builds its icons from was received before it reads the images those
/// tiles name, so a burst of tiles is read once and each tile is parsed by
/// then.
const Duration _sweepPause = Duration(milliseconds: 300);

/// How long a style asked for may take to load before the map gives back the
/// one it showed, as where its request failed: past both platforms' own
/// connection timeouts, so a failure they report comes first, and short
/// enough that a document that arrives and does not parse, which no request
/// fails for, leaves no map without its content for long.
const Duration _styleDeadline = Duration(seconds: 30);

/// The code `maplibre_gl` refuses a call of the style with where the map
/// holds no style that finished loading, on both platforms.
const String _styleNotReady = 'STYLE_NOT_READY';

/// The most TileJSON credits the map keeps by the address that answered
/// them, the oldest forgotten first: a style names one TileJSON per source.
const int _heardCreditsLimit = 64;

/// The renderer that draws a map engine's state on `maplibre_gl`'s map, and
/// the surface the engine asks what only a renderer knows (SPEC.md section
/// 8).
///
/// It draws every state the engine reports, the changes of a frame sent
/// together, each without awaiting the one before, and awaited once: the
/// base map's style, the camera, each source and each layer above the base
/// map in the order the one layer registry ranks them, every one above the
/// base map's own, and the markers and the waypoint being placed above them,
/// as layers of its own. A layer is MapLibre's style layer of its type, its
/// paint and layout set under their style names; a patch that sets a member
/// to `null` sets it back to its default.
///
/// The map is built on an empty style; MapLibre's request hook is handed the
/// rules the map's requests are sent under ([RequestRulesEngine]), the
/// client's credential for the Tile API's origin and the app's own rules,
/// before the engine's style is asked for, so the first request the map makes
/// carries the credential. The client's credential is read again as each
/// style is asked for, and the style asked for once the hook holds what it
/// reads. Each style that loads is read back (`getStyle`) for its own layers,
/// their labels and its sources' credits, then the engine's content is drawn
/// on it again and the engine told (`MapEngine.styleLoaded`). `maplibre_gl`
/// names no style in a load it tells, and may tell one late, so a load is
/// told only where the map, asked after it was handed the style asked for
/// last, holds a style that finished loading, once a sending, and while the
/// engine still asks for that style: a load of a style the map has since
/// been handed a newer one for is no load of the newer one.
///
/// What the hook hears of the map's requests is told to the engine, each
/// answer this map claims, the tile templates of the engine's sources or the
/// directory of the style asked for last holding its address, or that it
/// hears as the one live map: a failed request as `MapEngine.requestFailed`,
/// naming the source of the engine's own one of whose tile templates the
/// address lies under, its text before the template's first `{`, and no
/// source for any other; a failure at the address of the style asked for
/// last, as `MapEngine.styleFailed` beside it; and an answer of 200 to 299,
/// or 304, to a tile of such a source, received and not yet parsed, as
/// `MapEngine.tileLoaded`, once per source a batch. The hook reports the
/// successes of those templates alone, handed over again as the engine's
/// sources change. A refusal of the credential at the Tile API's origin, a
/// 401 or a 403, has the client's credential read again once a batch, and
/// where it changed the failures of the batch at that origin were of one the
/// map no longer sends, as is one whose request the hook says left under
/// headers other than those the map sends now: the hook is handed the new
/// one, each such failure is told to the engine as sent under a credential
/// the client no longer sends, whose rules tell such a refusal to nobody, and
/// a style refused so is asked for again once. A style that has not loaded
/// thirty seconds after it was asked for is told as failed, and the map given
/// back the one it showed. The credit a TileJSON the hook heard states, by the
/// address MapLibre asked for it at, credits the base map's source the style
/// names by that address where the style states no credit of its own.
///
/// `maplibre_gl` answers its queries asynchronously and a surface answers
/// the engine synchronously, so the renderer reads ahead: the projection is
/// MapLibre Native's own, computed from the camera `maplibre_gl` last
/// reported (`mapLibreProjection`); the features under a tap or a hovering
/// pointer are asked for, each layer the engine's query would ask about that
/// can draw a feature alone so each names the layer that drew it, before the
/// gesture is told, and a point query answers what was found at the point of
/// the last gesture told, and nothing elsewhere, while
/// `MapEngine.queryFeaturesAt` reads the renderer at any point. A hovering
/// pointer is read once a frame at most, at the move the frame ended on, with
/// one query of every layer the engine's hover asks about and, where it finds
/// any, one of each of them alone, never one per layer of the style; the frame
/// is told once its features are read, and they are read only while something
/// listens to the engine's events: a map nothing listens to asks MapLibre
/// nothing as a pointer hovers.
///
/// It is driven from the isolate the map is, and closed by the view that made
/// it, which lets the engine go of it.
final class MapLibreSurface implements MapSurface {
  /// A surface drawing [engine], which the engine draws on from now on,
  /// sending the map's requests through [hook], the process's own where it
  /// is `null`.
  MapLibreSurface(MapEngine engine, {MapRequestHook? hook})
    : _engine = engine,
      _hook = hook ?? MapRequestHook.shared {
    _images = StyleImagesEngine(glyphs: engine.glyphs, add: _addImage);
    engine.attach(this);
    _states = engine.subscribe().listen((_) => _schedule());
  }

  final MapEngine _engine;
  final MapRequestHook _hook;
  StreamSubscription<MapState>? _states;
  StyleImagesEngine? _images;
  RequestRulesEngine? _rules;
  MapLibreMapController? _controller;
  bool _closed = false;

  /// Called with `maplibre_gl`'s controller once the first style of the
  /// engine's is drawn.
  void Function(MapLibreMapController controller)? onReady;

  /// A count told each time the camera moves, frame by frame, for what is drawn
  /// over the map where a place is.
  final ValueNotifier<int> moves = ValueNotifier(0);

  /// The size the map is drawn at, in logical pixels.
  Size canvas = Size.zero;

  HexColor _accent = themeTokenValue(
    ElementTokens.standard.accent,
    ThemeScheme.light,
  );

  @override
  Future<Uint8List?> decodeImage(Uint8List bytes) async {
    // The platform's own codec, the one the engine decodes every image with,
    // so an elevation tile needs no package of its own to be read.
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        try {
          final pixels = await frame.image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          return pixels?.buffer.asUint8List(
            pixels.offsetInBytes,
            pixels.lengthInBytes,
          );
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } on Object {
      return null;
    }
  }

  bool _rulesSet = false;
  bool _placeholderLoaded = false;
  bool _hasAsked = false;
  Uri? _askedStyle;
  int _styleAsks = 0;
  bool _styleReady = false;
  bool _readyTold = false;
  _BaseStyle _base = _BaseStyle.empty;

  /// The timer that ends the wait for the style asked for last, told as
  /// failed where it has not loaded by then.
  Timer? _styleTimer;

  /// Whether the style asked for last was asked for again, its request
  /// refused under a credential the map no longer sends.
  bool _isStyleAskedAgain = false;

  /// Whether the style asked for again was handed MapLibre again, so a refusal
  /// heard from then on answers its second request.
  bool _isStyleSentAgain = false;

  /// The number of the ask whose style MapLibre was handed last.
  int _sentAsk = 0;

  /// How many times MapLibre was handed a style, each a sending of its own.
  int _styleSends = 0;

  /// The sending whose load was told last, which no other load is told for.
  int _shownSend = 0;

  /// The credit each TileJSON the hook heard states, by the address MapLibre
  /// asked for it at, the oldest first: a base map's source the style names
  /// by its TileJSON's address and credits no one is credited by it.
  final Map<String, String> _heardCredits = {};

  /// The engine's sources the live style holds, by their id.
  final Map<String, MapSource> _sources = {};

  /// The engine's layers the live style holds, in its order.
  final List<MapLayer> _layers = [];

  /// The position in [_layers] of each layer it holds, by the layer's id, so a frame finds a
  /// layer without a walk of every other.
  final Map<String, int> _heldAt = {};

  /// The engine's layers as the last frame that drew them found them, the very list: a frame
  /// whose state holds that list, and rebuilds no source, has no layer to add, change, remove or
  /// move, and reads none of them.
  List<MapLayer>? _drawnLayers;

  /// How many frames compared the engine's layers with those the style holds, which a frame
  /// holding the layers the last one drew does not: what a test reads to see a camera's or a
  /// cursor's frame skip them.
  @visibleForTesting
  int layerFrames = 0;

  bool _markersDrawn = false;
  List<MapMarker>? _drawnMarkers;
  HexColor? _drawnAccent;
  bool _editDrawn = false;
  List<double>? _drawnEdit;
  HexColor? _drawnEditAccent;

  /// The camera last drawn or reported, which a state holding it moves
  /// nowhere.
  CameraPose? _camera;

  /// Whether a frame's flush is scheduled.
  bool _flushScheduled = false;
  bool _flushing = false;
  bool _dirty = false;

  /// The gestures, each told once the one before it was.
  Future<void> _gestures = Future.value();

  /// The point the last gesture was at, under which [_queried] holds what was found.
  List<double>? _queriedPoint;
  Map<String, List<QueriedFeature>> _queried = const {};
  List<double>? _hoverAt;
  bool _hovering = false;
  int _hoverRun = 0;

  /// The frame callback that reads where a hovering pointer moved, while one is scheduled.
  int? _hoverFrame;

  /// Whether a sweep reads the images the features MapLibre loaded name.
  ///
  /// A sweep is due after a tile of a source an icon is built from arrived, or a layer building
  /// one was drawn.
  bool _sweeping = false;
  bool _isSweepDue = false;
  Timer? _sweepTimer;

  /// How many device pixels a logical pixel is, which the images the map
  /// paints are drawn at.
  set pixelRatio(double ratio) {
    _images?.pixelRatio = ratio;
  }

  /// The colour a marker naming none is drawn in, and the ring of the
  /// waypoint being placed: the scope's `accent` under the scheme in force.
  set accent(HexColor accent) {
    if (accent == _accent) return;
    _accent = accent;
    _schedule();
  }

  /// Takes the controller of the map `maplibre_gl` made, hands MapLibre's
  /// request hook the rules the map's requests are sent under, and asks for
  /// the engine's style once the hook holds them and the empty style the map
  /// was built on has loaded.
  void connect(MapLibreMapController controller) {
    if (_closed) return;
    _controller = controller;
    _camera = null;
    _rules?.close();
    final rules = RequestRulesEngine(
      _engine.client,
      appRules: _engine.requestRules,
      send: (rules, reported, credential, blocks) => _hook.apply(
        this,
        rules,
        reported,
        _heard,
        credential: credential,
        claims: _claims,
        blocksFirst: blocks,
      ),
    )..report(_ownPrefixes());
    _rules = rules;
    unawaited(
      rules.start().then((_) {
        _rulesSet = true;
        _advance();
      }),
    );
    _schedule();
  }

  /// Hears that a style loaded: the empty one the map was built on, which
  /// lets the engine's be asked for, or the one asked for last, which the
  /// engine's content is drawn on again.
  void styleLoaded() {
    if (_closed) return;
    if (!_placeholderLoaded) {
      _placeholderLoaded = true;
      _advance();
      return;
    }
    if (!_hasAsked) return;
    unawaited(_loadHeard());
  }

  /// Hears that the camera came to rest, tells the engine where, and answers
  /// the camera, or `null` where `maplibre_gl` reports none.
  CameraPose? cameraIdle() {
    if (_closed) return null;
    final pose = _poseOf(_controller?.cameraPosition);
    if (pose == null) return null;
    _camera = pose;
    _engine.cameraMoved(pose);
    return pose;
  }

  /// Hears the camera start to move, a gesture of the reader's where
  /// [isGesture] is true, which closes the readout as it starts.
  void cameraMoveStarted({required bool isGesture}) {
    if (_closed || !isGesture) return;
    _engine.gestureMoveStarted();
  }

  /// Hears the camera move a frame.
  void cameraMoving() {
    if (_closed) return;
    moves.value += 1;
  }

  /// Hears that the map drew every tile it waits for, and reads the image
  /// ids the layers build from the features loaded where a sweep is due.
  void mapIdle() {
    if (_isSweepDue) _sweepImages();
  }

  /// Tells the engine of a tap at [point] of the canvas, where `maplibre_gl`
  /// read [position], once the features under it are read.
  void tap(List<double> point, List<double> position) {
    _enqueue(() async {
      if (_engine.state.waypointEdit == null) {
        await _readAhead(point, PointQuery.features);
      }
      _engine.tapped(point, position);
    });
  }

  /// Tells the engine of a long press at [point] of the canvas, where
  /// `maplibre_gl` read [position], once the features under it are read
  /// where the readout opens on it, so the readout states what the map drew
  /// there (`map.readout.open`).
  void longTap(List<double> point, List<double> position) {
    _enqueue(() async {
      if (_engine.state.waypointEdit == null && _engine.isReadoutOn) {
        await _readAhead(point, PointQuery.features);
      }
      _engine.longTapped(point, position);
    });
  }

  /// Tells the engine a hovering pointer moved to [point] of the canvas, once
  /// the features of an itinerary under it are read: the move a frame ends on
  /// is read as the next frame begins, once a frame at most, and a move that
  /// lands while a read is out waits for the frame after it lands, so a pointer
  /// moving many times a frame costs one read.
  ///
  /// While nothing listens to the engine's events, the move is dropped and
  /// MapLibre is asked nothing.
  void hover(List<double> point) {
    if (_closed) return;
    if (!_engine.isHoverHeard) {
      _hoverAt = null;
      return;
    }
    _hoverAt = point;
    _scheduleHover();
  }

  /// Tells the engine a hovering pointer left the canvas at [point].
  void leave(List<double> point) {
    if (_closed) return;
    _hoverAt = null;
    _hoverRun += 1;
    _cancelHover();
    _engine.pointerLeft(point, projection.position(point));
  }

  /// Stops drawing, lets the engine go of the surface and lets go of MapLibre's
  /// request hook, which the map shown before it holds again.
  ///
  /// The engine is the app's, and stays as it is.
  void close() {
    if (_closed) return;
    _closed = true;
    unawaited(_states?.cancel());
    _states = null;
    _rules?.close();
    _hook.release(this);
    _sweepTimer?.cancel();
    _sweepTimer = null;
    _styleTimer?.cancel();
    _styleTimer = null;
    _cancelHover();
    _engine.detach(this);
  }

  @override
  ZoomBounds get zoomLimits =>
      const ZoomBounds(minZoom: nativeZoomFloor, maxZoom: nativeZoomCeiling);

  @override
  ScreenProjection get projection => mapLibreProjection(_shownCamera(), canvas);

  @override
  void move(CameraTarget target, CameraMotion motion) {
    _camera = _engine.state.camera;
    final controller = _controller;
    if (controller == null || _closed) return;
    final landing = target.appliedTo(_shownPose());
    final update = _cameraUpdate(landing);
    if (update == null) return;
    final Future<Object?> moved = switch (motion.kind) {
      CameraMotionKind.jump => controller.moveCamera(update),
      CameraMotionKind.ease => _ease(controller, update, motion.duration),
      CameraMotionKind.fly => controller.animateCamera(update),
    };
    // A move the map refuses leaves the map as MapLibre leaves it.
    moved.ignore();
  }

  @override
  CameraPose? frame(List<double> bounds, CameraFit fit, ZoomBounds window) {
    final viewport = cameraForBounds(
      bounds,
      [canvas.width, canvas.height],
      window,
      padding: fit.padding ?? const PixelPadding.all(0),
      maxZoom: fit.maxZoom,
    );
    if (viewport == null) return null;
    final framed = CameraPose(
      center: viewport.center,
      zoom: viewport.zoom,
      pitch: _shownPose().pitch,
      bearing: 0,
    );
    _camera = framed;
    final controller = _controller;
    if (controller != null && !_closed) {
      if (_cameraUpdate(framed) case final update?) {
        _ease(controller, update, fit.duration).ignore();
      }
    }
    return framed;
  }

  @override
  bool holdsLayer(String id) =>
      _styleReady && (_heldAt.containsKey(id) || _base.holdsLayer(id));

  @override
  bool holdsSource(String id) =>
      _styleReady && (_sources.containsKey(id) || _base.holdsSource(id));

  @override
  List<QueriedFeature> renderedFeatures(
    List<double> point,
    List<String> layers,
  ) {
    if (!_samePoint(_queriedPoint, point)) return const [];
    return _topmostFirst(_queried, layers);
  }

  @override
  Future<List<QueriedFeature>> queryRenderedFeatures(
    List<double> point,
    List<String> layers,
  ) async {
    final found = await _read(point, layers);
    if (_closed) return const [];
    return _topmostFirst(found, layers);
  }

  @override
  List<SymbolLabel> get symbolLabels {
    if (!_styleReady) return const [];
    return [
      for (final layer in _base.layers)
        if (layer.type == 'symbol' && layer.textField != null)
          SymbolLabel(layer.id, layer.textField),
      for (final layer in _layers)
        if (layer.type.value == 'symbol' &&
            layer.layout.containsKey('text-field'))
          SymbolLabel(layer.id, layer.layout['text-field']),
    ];
  }

  @override
  void relabel(String id, Object? label) {
    final controller = _controller;
    if (controller == null || _closed || !_styleReady) return;
    final written = label ?? _base.labelOf(id);
    if (written == null) return;
    controller
        .setLayerProperties(id, _StyleProperties({'text-field': written}))
        .ignore();
  }

  @override
  List<CreditedSource> get baseSources {
    if (!_styleReady) return const [];
    final zoom = _shownPose().zoom;
    final order = <String>[];
    final drawn = <String>{};
    for (final layer in _base.layers) {
      final source = layer.source;
      if (source == null) continue;
      if (!order.contains(source)) order.add(source);
      if (layer.draws(zoom)) drawn.add(source);
    }
    return [
      for (final id in order)
        CreditedSource(
          _base.attributionOf(id) ??
              switch (_base.tileJsonOf(id)) {
                final String address => _heardCredits[address],
                null => null,
              },
          isDrawn: drawn.contains(id),
        ),
    ];
  }

  /// Asks for the engine's style once the request hook holds the map's rules
  /// and the empty style has loaded; an engine with no style keeps the empty
  /// one.
  void _advance() {
    if (_closed || !_rulesSet || !_placeholderLoaded || _hasAsked) return;
    final style = _engine.state.style;
    if (style == null) {
      _hasAsked = true;
      _askedStyle = null;
      unawaited(_styleShown());
    } else {
      _askStyle(style);
    }
  }

  /// Asks MapLibre for [style], or the empty style where it is `null`, and
  /// forgets what the style held, which a new style holds none of.
  ///
  /// The client's credential is read again first, and the style asked for once
  /// the hook holds what changed, so the style and what it names are fetched
  /// with the credential the client holds now; a style that has not loaded by
  /// the deadline is told as failed.
  void _askStyle(Uri? style) {
    final controller = _controller;
    if (controller == null) return;
    _hasAsked = true;
    _askedStyle = style;
    _styleAsks += 1;
    _isStyleAskedAgain = false;
    _isStyleSentAgain = false;
    _forgetStyle();
    _styleTimer?.cancel();
    _styleTimer = null;
    final ask = _styleAsks;
    if (style == null) {
      _sendStyle(controller, emptyMapStyle, ask);
      return;
    }
    _styleTimer = Timer(_styleDeadline, () => _styleOverdue(ask));
    final held = _rules?.refresh();
    if (held == null) {
      _sendStyle(controller, '$style', ask);
      return;
    }
    unawaited(
      held.then((_) {
        if (_closed || ask != _styleAsks) return;
        _sendStyle(controller, '$style', ask);
      }),
    );
  }

  /// Asks MapLibre again for the style asked for last, once [held] completes
  /// with the hook holding the credential the client reads now, where its
  /// request was refused under one the map no longer sends: once an ask.
  void _askStyleAgain(Future<void> held) {
    final controller = _controller;
    final style = _askedStyle;
    if (_isStyleAskedAgain || controller == null || style == null) return;
    _isStyleAskedAgain = true;
    final ask = _styleAsks;
    unawaited(
      held.then((_) {
        if (_closed || ask != _styleAsks || _styleReady) return;
        _isStyleSentAgain = true;
        _sendStyle(controller, '$style', ask);
      }),
    );
  }

  /// Hands MapLibre [style] for the ask numbered [ask], a sending of its own,
  /// whose load alone is told from then on (`_loadHeard`).
  void _sendStyle(MapLibreMapController controller, String style, int ask) {
    _sentAsk = ask;
    _styleSends += 1;
    // A style the map refuses is told through its load, which never comes.
    controller.setStyle(style).ignore();
  }

  /// Hears MapLibre tell that a style loaded, and tells the engine where it is
  /// the style the map was handed last: `maplibre_gl` names no style in what it
  /// tells, and tells a load late, on iOS a turn of the main queue after it, so
  /// a load of a style asked for before may arrive once the map was handed a
  /// newer one.
  ///
  /// The map is asked, after that sending, whether its style has finished
  /// loading: MapLibre holds no style while one loads or after it failed
  /// (`mapView.style` on iOS, and on Android the style `maplibre_gl` holds,
  /// dropped as a style is set), and the platform answers the calls in the
  /// order they were made. A load is told where the answer is a style, a style
  /// MapLibre read from its cache included, once a sending, while the style the
  /// map was handed is still the one the engine asks for; a load the newer
  /// style is not yet sent, still loading or failed for is no style's the
  /// engine asks for, and is not told, its wait for the newer style kept.
  Future<void> _loadHeard() async {
    final controller = _controller;
    if (controller == null || !_isLoadOwed()) return;
    final send = _styleSends;
    try {
      await controller.getSourceIds();
    } on PlatformException catch (error) {
      if (error.code == _styleNotReady) return;
    } on Object {
      // Another failure says nothing of which style loaded, and the load is
      // told as it was before the map was asked.
    }
    if (_closed || send != _styleSends || !_isLoadOwed()) return;
    _shownSend = send;
    await _styleShown();
  }

  /// Whether a load is owed to the style the map was handed last: one the
  /// engine still asks for, handed over for the ask made last, and whose
  /// load was not told already.
  bool _isLoadOwed() =>
      _sentAsk == _styleAsks &&
      _styleSends != _shownSend &&
      _askedStyle == _engine.state.style;

  /// Tells the style of the ask numbered [ask] as failed where it has still
  /// not loaded, as where its request failed, which gives the map back the
  /// one it showed.
  void _styleOverdue(int ask) {
    _styleTimer = null;
    final style = _askedStyle;
    if (_closed || ask != _styleAsks || _styleReady || style == null) return;
    _engine
      ..requestFailed('$style', null, null)
      ..styleFailed();
  }

  void _forgetStyle() {
    _styleReady = false;
    _sources.clear();
    _layers.clear();
    _heldAt.clear();
    _drawnLayers = null;
    _markersDrawn = false;
    _editDrawn = false;
    _drawnMarkers = null;
    _drawnEdit = null;
    _drawnAccent = null;
    _drawnEditAccent = null;
    _queriedPoint = null;
    _queried = const {};
    _images?.reset();
  }

  /// Reads the style that loaded back, tells the engine, and draws the
  /// engine's content on it.
  Future<void> _styleShown() async {
    final controller = _controller;
    if (controller == null) return;
    final ask = _styleAsks;
    String? written;
    try {
      written = await controller.getStyle();
    } on Object {
      written = null;
    }
    // The engine asked for another style meanwhile, which the map is handed
    // next: this one is not the one shown.
    if (_closed || ask != _styleAsks || _askedStyle != _engine.state.style) {
      return;
    }
    _styleTimer?.cancel();
    _styleTimer = null;
    _forgetStyle();
    _base = _BaseStyle.parse(written);
    _styleReady = true;
    _images?.ensure(_base.answeredIds);
    _engine.styleLoaded();
    _schedule();
    if (!_readyTold) {
      _readyTold = true;
      onReady?.call(controller);
    }
  }

  void _schedule() {
    if (_closed || _flushScheduled) return;
    _flushScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _flushScheduled = false;
      unawaited(_flush());
    });
  }

  Future<void> _flush() async {
    if (_closed) return;
    if (_flushing) {
      _dirty = true;
      return;
    }
    _flushing = true;
    try {
      await _draw();
    } finally {
      _flushing = false;
    }
    if (_dirty) {
      _dirty = false;
      _schedule();
    }
  }

  /// Draws the state the engine holds now, each part that differs from what
  /// the map shows, and waits once for every call it made.
  Future<void> _draw() async {
    final controller = _controller;
    if (controller == null || _closed) return;
    final state = _engine.state;
    final calls = <Future<void>>[];
    // The hook reports the tiles of the engine's sources received, as they
    // stand now.
    _rules?.report(_ownPrefixes());
    if (_camera != state.camera) {
      _camera = state.camera;
      if (_cameraUpdate(state.camera) case final update?) {
        calls.add(_quiet(controller.moveCamera(update)));
      }
    }
    if (_hasAsked && state.style != _askedStyle) _askStyle(state.style);
    if (_styleReady) {
      _drawContent(controller, state, calls);
      _drawMarkers(controller, state.markers, calls);
      _drawEdit(controller, state.waypointEdit?.position, calls);
    }
    await Future.wait(calls);
  }

  void _drawContent(
    MapLibreMapController controller,
    MapState state,
    List<Future<void>> calls,
  ) {
    final wantedSources = {
      for (final source in state.sources) source.id: source,
    };
    final wanted = state.layers;
    final rebuilt = {
      for (final entry in _sources.entries)
        if (!_sameTiling(entry.value, wantedSources[entry.key])) entry.key,
    };
    // The layers the last frame drew, with no source rebuilt beneath them: nothing to compare.
    final layersDrawn = identical(wanted, _drawnLayers) && rebuilt.isEmpty;
    if (!layersDrawn) _removeLayers(controller, wanted, rebuilt, calls);
    for (final id in rebuilt) {
      calls.add(_quiet(controller.removeSource(id)));
      _sources.remove(id);
    }
    final named = <Object?>[];
    var buildsIcons = false;
    for (final source in state.sources) {
      final held = _sources[source.id];
      if (held == null) {
        calls.add(_quiet(_addSource(controller, source)));
        _sources[source.id] = source;
        named.add(source.data?.toJson());
      } else if (held != source) {
        if (source.data case final data?) {
          final json = data.toJson();
          calls.add(
            _quiet(
              controller.setGeoJsonSource(source.id, _mapLibreGeoJson(json)),
            ),
          );
          named.add(json);
        }
        _sources[source.id] = source;
      }
    }
    if (!layersDrawn) {
      layerFrames += 1;
      for (var index = 0; index < wanted.length; index += 1) {
        final layer = wanted[index];
        final heldAt = _heldAt[layer.id];
        if (heldAt == null) {
          final below = _belowOf(wanted, index);
          calls.add(_quiet(_addLayer(controller, layer, below)));
          final at = _heldAt[below] ?? _layers.length;
          _layers.insert(at, layer);
          _index(from: at);
          named.add([layer.paint, layer.layout]);
          buildsIcons = buildsIcons || _buildsIcons(layer);
        } else if (_layers[heldAt] != layer) {
          calls.addAll(_updateLayer(controller, _layers[heldAt], layer));
          _layers[heldAt] = layer;
          named.add([layer.paint, layer.layout]);
          buildsIcons = buildsIcons || _buildsIcons(layer);
        }
      }
      _orderLayers(controller, wanted, calls);
      _drawnLayers = wanted;
    }
    if (named.isNotEmpty) _images?.ensure(answeredIdsIn(named));
    // The features a newly drawn icon layer reads may already be loaded, and
    // MapLibre may serve its tiles from its own cache without asking again.
    if (buildsIcons) _scheduleSweep();
  }

  /// Removes from the style each layer it holds that [wanted] holds no
  /// longer, holds as a layer of another kind, or draws from a source in
  /// [rebuilt], in the order the style holds them.
  void _removeLayers(
    MapLibreMapController controller,
    List<MapLayer> wanted,
    Set<String> rebuilt,
    List<Future<void>> calls,
  ) {
    final wantedById = {for (final layer in wanted) layer.id: layer};
    final removed = <String>{};
    for (final layer in _layers) {
      final next = wantedById[layer.id];
      if (next == null ||
          rebuilt.contains(layer.source) ||
          !_sameKind(layer, next)) {
        calls.add(_quiet(controller.removeLayer(layer.id)));
        removed.add(layer.id);
      }
    }
    if (removed.isEmpty) return;
    _layers.removeWhere((layer) => removed.contains(layer.id));
    _index();
  }

  /// Moves the layers the style holds into the order of [wanted] where they
  /// stand in another, each beneath the one above it, the topmost beneath the
  /// renderer's own.
  void _orderLayers(
    MapLibreMapController controller,
    List<MapLayer> wanted,
    List<Future<void>> calls,
  ) {
    final wantedOrder = [
      for (final layer in wanted)
        if (_heldAt.containsKey(layer.id)) layer.id,
    ];
    var inOrder = wantedOrder.length == _layers.length;
    for (var at = 0; inOrder && at < wantedOrder.length; at += 1) {
      inOrder = _layers[at].id == wantedOrder[at];
    }
    if (inOrder) return;
    var above = _ownBottom();
    for (final id in wantedOrder.reversed) {
      calls.add(_quiet(controller.moveLayer(id, belowLayerId: above)));
      above = id;
    }
    final rank = {
      for (var at = 0; at < wantedOrder.length; at += 1) wantedOrder[at]: at,
    };
    _layers.sort((a, b) => (rank[a.id] ?? -1) - (rank[b.id] ?? -1));
    _index();
  }

  /// Notes the position of each layer [_layers] holds from [from] on.
  void _index({int from = 0}) {
    for (var at = from; at < _layers.length; at += 1) {
      _heldAt[_layers[at].id] = at;
    }
    if (from == 0) {
      _heldAt.removeWhere(
        (id, at) => at >= _layers.length || _layers[at].id != id,
      );
    }
  }

  /// The id of the layer a layer the registry ranks at [index] of [wanted] is
  /// added beneath: the lowest drawn one above it, else the lowest of the
  /// renderer's own, else none, which adds it on top.
  String? _belowOf(List<MapLayer> wanted, int index) {
    for (var above = index + 1; above < wanted.length; above += 1) {
      final id = wanted[above].id;
      if (_heldAt.containsKey(id)) return id;
    }
    return _ownBottom();
  }

  /// The lowest layer of the renderer's own the style holds, or `null`.
  String? _ownBottom() => _markersDrawn
      ? _markersId
      : _editDrawn
      ? _editId
      : null;

  void _drawMarkers(
    MapLibreMapController controller,
    List<MapMarker> markers,
    List<Future<void>> calls,
  ) {
    if (_markersDrawn &&
        _drawnAccent == _accent &&
        listEquals(_drawnMarkers, markers)) {
      return;
    }
    final accent = _colorOf(_accent);
    final features = <Object?>[];
    for (var index = 0; index < markers.length; index += 1) {
      final marker = markers[index];
      if (marker.position.length < 2) continue;
      final pin = describeMarkerPin(
        color: marker.color,
        glyph: marker.glyph,
        set: _engine.glyphs,
      );
      final image =
          '${_ownPrefix}pin-${pin.fill ?? _accent.hex}-${pin.glyph ?? '.'}';
      _images?.ensurePin(image, pin, accent);
      features.add({
        'type': 'Feature',
        'id': index,
        'geometry': {
          'type': 'Point',
          'coordinates': [marker.position[0], marker.position[1]],
        },
        'properties': {'image': image, 'rank': index},
      });
    }
    final data = <String, dynamic>{
      'type': 'FeatureCollection',
      'features': features,
    };
    if (_markersDrawn) {
      calls.add(_quiet(controller.setGeoJsonSource(_markersId, data)));
    } else {
      calls
        ..add(
          _quiet(
            controller.addSource(
              _markersId,
              GeojsonSourceProperties(data: data),
            ),
          ),
        )
        ..add(
          _quiet(
            controller.addLayer(
              _markersId,
              _markersId,
              const SymbolLayerProperties(
                iconImage: ['get', 'image'],
                iconAllowOverlap: true,
                iconIgnorePlacement: true,
                iconAnchor: 'center',
                symbolSortKey: ['get', 'rank'],
              ),
              belowLayerId: _editDrawn ? _editId : null,
              enableInteraction: false,
            ),
          ),
        );
      _markersDrawn = true;
    }
    _drawnMarkers = markers;
    _drawnAccent = _accent;
  }

  void _drawEdit(
    MapLibreMapController controller,
    List<double>? position,
    List<Future<void>> calls,
  ) {
    final ring = _accent.hex;
    if (_editDrawn &&
        geoEquals(_drawnEdit, position) &&
        _drawnEditAccent == _accent) {
      return;
    }
    final data = <String, dynamic>{
      'type': 'FeatureCollection',
      'features': [
        if (position != null && position.length >= 2)
          {
            'type': 'Feature',
            'geometry': {
              'type': 'Point',
              'coordinates': [position[0], position[1]],
            },
            'properties': <String, Object?>{},
          },
      ],
    };
    final properties = CircleLayerProperties(
      circleRadius: _editRadius,
      circleColor: '#ffffff',
      circleStrokeColor: ring,
      circleStrokeWidth: _editRing,
    );
    if (_editDrawn) {
      calls
        ..add(_quiet(controller.setGeoJsonSource(_editId, data)))
        ..add(
          _quiet(
            controller.setLayerProperties(
              _editId,
              _StyleProperties({'circle-stroke-color': ring}),
            ),
          ),
        );
    } else {
      calls
        ..add(
          _quiet(
            controller.addSource(_editId, GeojsonSourceProperties(data: data)),
          ),
        )
        ..add(
          _quiet(
            controller.addLayer(
              _editId,
              _editId,
              properties,
              enableInteraction: false,
            ),
          ),
        );
      _editDrawn = true;
    }
    _drawnEdit = position;
    _drawnEditAccent = _accent;
  }

  Future<void> _addSource(MapLibreMapController controller, MapSource source) {
    final zoom = source.zoom;
    final minzoom = zoom?.minZoom;
    final maxzoom = zoom?.maxZoom;
    final tileSize = source.tileSize?.toDouble();
    if (source.data case final data?) {
      return controller.addSource(
        source.id,
        GeojsonSourceProperties(
          data: _mapLibreGeoJson(data.toJson()),
          attribution: source.attribution,
        ),
      );
    }
    if (source.kind == MapSourceKind.vector) {
      return controller.addSource(
        source.id,
        VectorSourceProperties(
          tiles: source.tiles,
          minzoom: minzoom ?? 0,
          maxzoom: maxzoom ?? 22,
          attribution: source.attribution,
        ),
      );
    }
    if (source.kind == MapSourceKind.raster) {
      return controller.addSource(
        source.id,
        RasterSourceProperties(
          tiles: source.tiles,
          minzoom: minzoom ?? 0,
          maxzoom: maxzoom ?? 22,
          tileSize: tileSize,
          attribution: source.attribution,
        ),
      );
    }
    if (source.kind == MapSourceKind.rasterDem) {
      return controller.addSource(
        source.id,
        RasterDemSourceProperties(
          tiles: source.tiles,
          minzoom: minzoom ?? 0,
          maxzoom: maxzoom ?? 22,
          tileSize: tileSize,
          attribution: source.attribution,
        ),
      );
    }
    return Future.value();
  }

  Future<void> _addLayer(
    MapLibreMapController controller,
    MapLayer layer,
    String? below,
  ) async {
    final json = <String, dynamic>{...layer.layout, ...layer.paint};
    final properties = _typedProperties(layer.type.value, json);
    if (properties == null) return;
    final readsRaster =
        properties is RasterLayerProperties ||
        properties is HillshadeLayerProperties ||
        properties is BackgroundLayerProperties;
    final zoom = layer.zoom;
    final added = controller.addLayer(
      layer.source,
      layer.id,
      properties,
      belowLayerId: below,
      enableInteraction: false,
      sourceLayer: readsRaster ? null : layer.sourceLayer,
      minzoom: zoom?.minZoom,
      maxzoom: zoom?.maxZoom,
      filter: readsRaster ? null : layer.filter,
    );
    // A member the typed properties do not name is set as it is written.
    final kept = properties.toJson().keys.toSet();
    final rest = {
      for (final entry in json.entries)
        if (!kept.contains(entry.key)) entry.key: entry.value,
    };
    if (rest.isEmpty) return added;
    await Future.wait([
      added,
      controller.setLayerProperties(layer.id, _StyleProperties(rest)),
    ]);
  }

  List<Future<void>> _updateLayer(
    MapLibreMapController controller,
    MapLayer held,
    MapLayer next,
  ) {
    final calls = <Future<void>>[];
    final changed = <String, dynamic>{
      ..._changes(held.layout, next.layout),
      ..._changes(held.paint, next.paint),
    };
    if (changed.isNotEmpty) {
      calls.add(
        _quiet(
          controller.setLayerProperties(next.id, _StyleProperties(changed)),
        ),
      );
    }
    final readsRaster =
        next.type.value == 'raster' ||
        next.type.value == 'hillshade' ||
        next.type.value == 'background';
    if (!readsRaster && !geoEquals(held.filter, next.filter)) {
      calls.add(_quiet(controller.setLayerFilter(next.id, next.filter)));
    }
    if (held.zoom != next.zoom) {
      final zoom = next.zoom;
      final low = (zoom?.minZoom ?? 0).clamp(0, _layerZoomCeiling).toDouble();
      final high = (zoom?.maxZoom ?? _layerZoomCeiling)
          .clamp(low, _layerZoomCeiling)
          .toDouble();
      calls.add(_quiet(controller.setLayerZoomRange(next.id, low, high)));
    }
    return calls;
  }

  Future<void> _addImage(String id, Uint8List png, double pixelRatio) async {
    final controller = _controller;
    if (controller == null || _closed || !_styleReady) {
      throw StateError('no style takes the image');
    }
    await controller.addImage(id, png, false, pixelRatio);
  }

  /// Whether [layer] is a symbol layer building its icon's id from the
  /// properties of the features of tiles MapLibre loads, which only a sweep
  /// of those features reads.
  bool _buildsIcons(MapLayer layer) =>
      layer.type.value == 'symbol' &&
      layer.layout['icon-image'] is List<Object?> &&
      _sources[layer.source]?.data == null;

  /// Makes a sweep due, run once no tile of a source an icon is built from
  /// has arrived for [_sweepPause], or as the map next comes to idle,
  /// whichever comes first.
  void _scheduleSweep() {
    if (_closed) return;
    _isSweepDue = true;
    _sweepTimer?.cancel();
    _sweepTimer = Timer(_sweepPause, () {
      _sweepTimer = null;
      if (_isSweepDue) _sweepImages();
    });
  }

  /// Reads, off the features MapLibre loaded, the image ids the symbol layers
  /// drawn build from a feature's properties, and hands the style those the map
  /// answers.
  ///
  /// A sweep made due while one reads runs once it ends.
  void _sweepImages() {
    final controller = _controller;
    final images = _images;
    if (controller == null || images == null || !_styleReady || _sweeping) {
      return;
    }
    _isSweepDue = false;
    _sweepTimer?.cancel();
    _sweepTimer = null;
    final built = [
      for (final layer in _layers)
        if (_buildsIcons(layer)) layer,
    ];
    if (built.isEmpty) return;
    _sweeping = true;
    unawaited(() async {
      try {
        for (final layer in built) {
          final List<Object?> features;
          try {
            features = await controller.querySourceFeatures(
              layer.source,
              layer.sourceLayer,
              null,
            );
          } on Object {
            continue;
          }
          if (_closed || !_styleReady) return;
          final expression = layer.layout['icon-image'];
          images.ensure({
            for (final feature in features)
              if (feature case {'properties': final Map<Object?, Object?> p})
                ?idBuiltBy(expression, {
                  for (final entry in p.entries) '${entry.key}': entry.value,
                }),
          });
        }
      } finally {
        _sweeping = false;
        if (_isSweepDue && !_closed) _scheduleSweep();
      }
    }());
  }

  /// Tells the engine what the hook heard of the map's requests, in the
  /// order it heard it: each failure, at its address, carrying its status
  /// where an answer carried one, from the source of the engine's own whose
  /// tile templates the address lies under, and as the style failing where it
  /// is the address of the style asked for last; and each tile of such a
  /// source received, once a batch for each source until a failure of that
  /// source, which a sweep of the images it names follows where an icon is
  /// built from it.
  ///
  /// A refusal of the credential at the Tile API's origin has the client's
  /// credential read again, once a batch: where the read moved the number of
  /// the client's headers on, the failures of the batch at that origin were
  /// of a credential the map no longer sends, and a read that sends the same
  /// headers again, after a handover that failed, moved nothing. So is a
  /// failure there of a request the hook judged stale, its headers other than
  /// the ones the map that signed it gives now, this map or another, in
  /// whichever batch it arrives: the requests MapLibre sent before the hook
  /// held the new headers are answered over many frames. Each is told to the
  /// engine as sent under a credential the client no longer sends, and where
  /// the engine gives it up as a refusal of that credential, a refused style
  /// is asked for again instead, once an ask: refused so again, it is told to
  /// nobody, and the map given back the base map it showed, which no wait of
  /// the style's tells later. A failure there while the client's credential
  /// cannot be read, of a request that left under the headers the map gives
  /// now, is of a request that left with no credential for want of one: it is
  /// told as an error carrying what the read threw, whatever it met, and a
  /// style failing so gives the map back the base map it showed.
  void _heard(List<RequestAnswer> answers) {
    if (_closed) return;
    final loaded = <String>{};
    var sweep = false;
    final rules = _rules;
    final origin = rules?.tileOrigin;
    var isRead = false;
    var isMoved = false;
    Future<void>? sending;
    for (final answer in answers) {
      // A TileJSON's credit is kept for the base map's source the style names
      // by that address, whichever arrives first, the style or the TileJSON.
      if (answer.attribution case final credit?) {
        _heardCredits
          ..remove(answer.url)
          ..[answer.url] = credit;
        if (_heardCredits.length > _heardCreditsLimit) {
          _heardCredits.remove(_heardCredits.keys.first);
        }
        continue;
      }
      final source = _sourceOf(answer.url);
      if (!answer.isFailure) {
        if (source == null || !loaded.add(source)) continue;
        _engine.tileLoaded(source);
        sweep =
            sweep ||
            _layers.any(
              (layer) => layer.source == source && _buildsIcons(layer),
            );
        continue;
      }
      final asked = _askedStyle;
      final isStyle = asked != null && _sameAddress(answer.url, asked);
      // Only a request to the Tile API's origin carries the client's
      // credential, so only its answer can refuse one the map gave up.
      var superseded = false;
      if (rules != null && origin != null && origin.hasMatch(answer.url)) {
        if (!isRead && isCredentialRefusal(answer.status)) {
          isRead = true;
          final before = rules.credential;
          sending = rules.refresh();
          isMoved = rules.credential != before;
        }
        superseded = isMoved || answer.isSuperseded;
      }
      // A request that left while the client's credential could not be read
      // carried none, and is told as never having left for want of one.
      final unreadable =
          rules != null &&
              origin != null &&
              origin.hasMatch(answer.url) &&
              !superseded
          ? rules.unreadable
          : null;
      final isGivenUp = _engine.requestFailed(
        answer.url,
        answer.status,
        source,
        superseded: superseded,
        cause: unreadable,
      );
      if (isGivenUp) {
        if (isStyle && _isStyleSentAgain) {
          // The style asked for again was refused again under a credential
          // the map no longer sends: told to nobody, the base map shown
          // before it given back, and no wait of its own tells it later.
          _styleTimer?.cancel();
          _styleTimer = null;
          _engine.styleFailed();
          continue;
        }
        final held = sending ?? rules?.held;
        if (isStyle && held != null) _askStyleAgain(held);
        continue;
      }
      if (source != null) loaded.remove(source);
      if (isStyle) {
        _styleTimer?.cancel();
        _styleTimer = null;
        _engine.styleFailed();
      }
    }
    if (sweep) _scheduleSweep();
  }

  /// Whether [url] is an address of this map's, which the hook tells it of:
  /// under the tile template of one of the engine's sources, or under the
  /// directory of the style asked for last, where a terrain of the Tile API's
  /// holds its style, its sources' tiles, its sprites and its glyphs.
  bool _claims(String url) {
    if (_sourceOf(url) != null) return true;
    final style = _askedStyle;
    return style != null && _isUnderDirectory(url, style);
  }

  /// The tile templates' text before their first `{` of the engine's own
  /// sources, in their order, each once: what the hook reports the successes
  /// of.
  List<String> _ownPrefixes() => {
    for (final source in _engine.state.sources)
      for (final template in source.tiles)
        if (_prefixOf(template) case final prefix when prefix.isNotEmpty)
          prefix,
  }.toList();

  /// The id of the source of the engine's own one of whose tile templates
  /// [url] lies under, read by the template's text before its first `{`, or
  /// `null` where none does: a base map's tile, a style, a sprite or a glyph.
  String? _sourceOf(String url) {
    for (final source in _engine.state.sources) {
      for (final template in source.tiles) {
        final prefix = _prefixOf(template);
        if (prefix.isNotEmpty && url.startsWith(prefix)) return source.id;
      }
    }
    return null;
  }

  void _enqueue(Future<void> Function() report) {
    _gestures = _gestures.then((_) async {
      if (_closed) return;
      try {
        await report();
      } on Object {
        // A gesture that cannot be read is told to nobody.
      }
    });
  }

  /// Reads where a hovering pointer moved as the next frame begins, unless a
  /// frame is scheduled to already or a read is out, which schedules one as it
  /// lands.
  void _scheduleHover() {
    if (_closed || _hovering || _hoverFrame != null) return;
    _hoverFrame = SchedulerBinding.instance.scheduleFrameCallback((_) {
      _hoverFrame = null;
      unawaited(_hover());
    });
  }

  /// Drops a read of a hovering pointer scheduled for the next frame.
  void _cancelHover() {
    if (_hoverFrame case final frame?) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
      _hoverFrame = null;
    }
  }

  /// Reads the features under the move the pointer ended the frame on and
  /// tells the engine of it, then schedules the next frame's read where the
  /// pointer moved while this one was out.
  Future<void> _hover() async {
    final point = _hoverAt;
    _hoverAt = null;
    // A listener that let go before the frame asks for nothing.
    if (_closed || point == null || !_engine.isHoverHeard) return;
    final run = _hoverRun;
    _hovering = true;
    try {
      await _readAhead(point, PointQuery.itineraries);
    } finally {
      _hovering = false;
    }
    if (_closed) return;
    // A pointer that left while the read was out is told nothing of it.
    if (run == _hoverRun) {
      _engine
        ..pointerMoved(point, projection.position(point))
        ..frameDrawn();
    }
    if (_hoverAt != null) _scheduleHover();
  }

  /// Reads, ahead of a gesture at [point], the features of the layers the
  /// engine's point [query] asks about, and holds them as what a point query
  /// at [point] answers.
  Future<void> _readAhead(List<double> point, PointQuery query) async {
    final found = await _read(point, _engine.pointQueryLayers(query));
    _queriedPoint = point;
    _queried = found;
  }

  /// Reads the features the layers of [ids] drew at [point], by the layer that
  /// drew each: only the layers the live style holds that can draw a feature
  /// are asked about, a raster, a hillshade and a background never.
  ///
  /// Where several are, one query of them all comes first and each is asked
  /// alone, so each feature names its layer, only where it found any.
  Future<Map<String, List<QueriedFeature>>> _read(
    List<double> point,
    List<String> ids,
  ) async {
    final controller = _controller;
    final layers = [
      for (final layer in _layers)
        if (ids.contains(layer.id) &&
            _featureLayerTypes.contains(layer.type.value))
          layer,
    ];
    final found = <String, List<QueriedFeature>>{};
    if (controller == null ||
        !_styleReady ||
        layers.isEmpty ||
        point.length < 2 ||
        !point[0].isFinite ||
        !point[1].isFinite) {
      return found;
    }
    final at = math.Point<double>(point[0], point[1]);
    if (layers.length > 1) {
      final any = await _features(
        controller.queryRenderedFeatures(at, [
          for (final layer in layers) layer.id,
        ], null),
      );
      if (any.isEmpty) return found;
    }
    final answers = await Future.wait([
      for (final layer in layers)
        _features(controller.queryRenderedFeatures(at, [layer.id], null)),
    ]);
    for (var index = 0; index < layers.length; index += 1) {
      final layer = layers[index];
      final features = [
        for (final json in answers[index]) ?_featureOf(json, layer),
      ];
      if (features.isNotEmpty) found[layer.id] = features;
    }
    return found;
  }

  /// The features of [found] the layers of [ids] drew, topmost first.
  List<QueriedFeature> _topmostFirst(
    Map<String, List<QueriedFeature>> found,
    List<String> ids,
  ) => [
    for (final layer in _layers.reversed)
      if (ids.contains(layer.id)) ...?found[layer.id],
  ];

  /// The camera the map shows, as `maplibre_gl` last reported it, or the engine's before the map
  /// is made.
  CameraPosition get shownCamera => _shownCamera();

  CameraPosition _shownCamera() {
    if (_controller?.cameraPosition case final shown?) return shown;
    final camera = _engine.state.camera;
    return CameraPosition(
      target: LatLng(
        camera.center.length > 1 ? camera.center[1] : 0,
        camera.center.isNotEmpty ? camera.center[0] : 0,
      ),
      zoom: camera.zoom,
      bearing: camera.bearing,
      tilt: camera.pitch,
    );
  }

  CameraPose _shownPose() =>
      _poseOf(_controller?.cameraPosition) ?? _engine.state.camera;

  @override
  String toString() =>
      'MapLibreSurface(canvas: $canvas, layers: ${_layers.length}, '
      'sources: ${_sources.length})';
}

/// [future] with what it answers and what it throws dropped, for a call
/// awaited beside others: a call the map refuses leaves the map as MapLibre
/// leaves it, and the calls beside it are still awaited.
Future<void> _quiet(Future<Object?> future) =>
    future.then<void>((_) {}, onError: (Object _) {});

/// The features [future] answers, none where it fails.
Future<List<Object?>> _features(Future<List<Object?>> future) =>
    future.then<List<Object?>>(
      (features) => features,
      onError: (Object _) => const <Object?>[],
    );

/// Eases [controller]'s camera by [update] over [duration], half a second
/// where none is stated, a move at once where it is none.
Future<Object?> _ease(
  MapLibreMapController controller,
  CameraUpdate update,
  Duration? duration,
) {
  final time = duration ?? _easeTime;
  if (time <= Duration.zero) return controller.moveCamera(update);
  return controller.easeCamera(update, duration: time);
}

/// `maplibre_gl`'s camera update to [pose], or `null` where its centre or a
/// number names no camera.
CameraUpdate? _cameraUpdate(CameraPose pose) {
  if (pose.center.length < 2) return null;
  final longitude = pose.center[0];
  final latitude = pose.center[1];
  if (!longitude.isFinite ||
      !latitude.isFinite ||
      latitude < -90 ||
      latitude > 90 ||
      !pose.zoom.isFinite ||
      !pose.pitch.isFinite ||
      !pose.bearing.isFinite) {
    return null;
  }
  return CameraUpdate.newCameraPosition(
    CameraPosition(
      target: LatLng(latitude, longitude),
      zoom: pose.zoom,
      bearing: pose.bearing,
      tilt: pose.pitch,
    ),
  );
}

/// The camera `maplibre_gl` reported as a pose, or `null` for none.
CameraPose? _poseOf(CameraPosition? camera) {
  if (camera == null) return null;
  return CameraPose(
    center: [camera.target.longitude, camera.target.latitude],
    zoom: camera.zoom,
    pitch: camera.tilt,
    bearing: camera.bearing,
  );
}

/// Whether [a] and [b] are one point of the canvas.
bool _samePoint(List<double>? a, List<double> b) =>
    a != null && a.length >= 2 && b.length >= 2 && a[0] == b[0] && a[1] == b[1];

/// Whether [url], an address a platform states, is the one [asked] names:
/// the same scheme, host, port, path and query, each read as an address
/// reads it rather than as the text the platform wrote.
bool _sameAddress(String url, Uri asked) {
  final heard = Uri.tryParse(url);
  if (heard == null) return false;
  String pathOf(Uri address) => address.path.isEmpty ? '/' : address.path;
  final heardQuery = heard.queryParametersAll;
  final askedQuery = asked.queryParametersAll;
  return heard.scheme == asked.scheme &&
      heard.host.toLowerCase() == asked.host.toLowerCase() &&
      heard.port == asked.port &&
      pathOf(heard) == pathOf(asked) &&
      heardQuery.length == askedQuery.length &&
      heardQuery.entries.every(
        (entry) => listEquals(entry.value, askedQuery[entry.key]),
      );
}

/// [template]'s text before its first `{`, which every tile it names starts
/// with: the whole template where it has none.
String _prefixOf(String template) {
  final opening = template.indexOf('{');
  return opening < 0 ? template : template.substring(0, opening);
}

/// Whether [url], an address a platform states, lies under the directory of
/// [style]: the same scheme, host and port, each read as an address reads it,
/// and a path starting with the style's path, which its query and its fragment
/// are no part of, up to and including its last `/`.
///
/// A style whose address holds no path claims nothing by its directory, as in
/// `sdk-swift` and `sdk-kotlin`.
bool _isUnderDirectory(String url, Uri style) {
  final heard = Uri.tryParse(url);
  if (heard == null || !heard.hasAuthority || !style.hasAuthority) {
    return false;
  }
  final path = style.path;
  final slash = path.lastIndexOf('/');
  if (slash < 0) return false;
  final directory = path.substring(0, slash + 1);
  final heardPath = heard.path.isEmpty ? '/' : heard.path;
  return heard.scheme == style.scheme &&
      heard.host.toLowerCase() == style.host.toLowerCase() &&
      heard.port == style.port &&
      heardPath.startsWith(directory);
}

/// The GeoJSON FeatureCollection [collection] as MapLibre is handed it: each
/// feature whose geometry is a GeometryCollection laid out as one feature per
/// geometry it holds, each with the feature's id and properties, a
/// GeometryCollection held in another read in turn. A segment's geometry is
/// one, its routed LineString and a MultiPoint of the points it was routed
/// through (`ItinerarySegment.geojson`).
///
/// MapLibre on iOS, handed a feature of a GeometryCollection as `maplibre_gl`
/// hands it GeoJSON, throws an exception nothing catches and ends the app.
/// Every other platform draws such a feature as the geometries it holds, so
/// laid out so the map draws the same everywhere. A collection holding no such
/// feature is handed as it is.
Map<String, Object?> _mapLibreGeoJson(Map<String, Object?> collection) {
  final features = collection['features'];
  if (features is! List || !features.any(_holdsCollection)) return collection;
  return {
    ...collection,
    'features': [for (final feature in features) ..._laidOut(feature)],
  };
}

/// Whether [feature] is a feature whose geometry is a GeometryCollection.
bool _holdsCollection(Object? feature) =>
    feature is Map && _isCollection(feature['geometry']);

/// Whether [geometry] is a GeometryCollection.
bool _isCollection(Object? geometry) =>
    geometry is Map && geometry['type'] == 'GeometryCollection';

/// The features MapLibre is handed for [feature]: itself, or one per geometry
/// its GeometryCollection holds, none for a collection holding none.
Iterable<Object?> _laidOut(Object? feature) sync* {
  if (feature is! Map || !_isCollection(feature['geometry'])) {
    yield feature;
    return;
  }
  for (final geometry in _geometries(feature['geometry'])) {
    yield <Object?, Object?>{...feature, 'geometry': geometry};
  }
}

/// The geometries [geometry] holds, itself where it is no GeometryCollection,
/// and those of a GeometryCollection it holds read in turn.
Iterable<Object?> _geometries(Object? geometry) sync* {
  if (geometry is! Map || !_isCollection(geometry)) {
    yield geometry;
    return;
  }
  final held = geometry['geometries'];
  if (held is! List) return;
  for (final member in held) {
    yield* _geometries(member);
  }
}

/// Whether [next] draws from the same tiles as [held], or the same GeoJSON
/// source whatever its features, so it is kept rather than built again.
bool _sameTiling(MapSource held, MapSource? next) =>
    next != null &&
    next.kind == held.kind &&
    (next.data == null) == (held.data == null) &&
    geoEquals(next.tiles, held.tiles) &&
    next.zoom == held.zoom &&
    next.tileSize == held.tileSize &&
    next.attribution == held.attribution;

/// Whether [next] is the layer [held] is, as a style holds it: its type, its
/// source and its source layer, which no call changes in place.
bool _sameKind(MapLayer held, MapLayer next) =>
    held.type == next.type &&
    held.source == next.source &&
    held.sourceLayer == next.sourceLayer;

/// The members of [next] that differ from [held], a member [next] lacks as
/// `null`, which sets it back to its default.
Map<String, dynamic> _changes(
  Map<String, Object?> held,
  Map<String, Object?> next,
) => {
  for (final key in {...held.keys, ...next.keys})
    if (!geoEquals(held[key], next[key])) key: next[key],
};

/// The colour [color] paints.
Color _colorOf(HexColor color) => hexColor(color);

/// `maplibre_gl`'s typed properties of a layer of [type], read from [json],
/// its paint and layout members under their style names, or `null` for a
/// type MapLibre draws no layer of.
LayerProperties? _typedProperties(String type, Map<String, dynamic> json) =>
    switch (type) {
      'line' => LineLayerProperties.fromJson(json),
      'fill' => FillLayerProperties.fromJson(json),
      'circle' => CircleLayerProperties.fromJson(json),
      'symbol' => SymbolLayerProperties.fromJson(json),
      'raster' => RasterLayerProperties.fromJson(json),
      'hillshade' => HillshadeLayerProperties.fromJson(json),
      'fill-extrusion' => FillExtrusionLayerProperties.fromJson(json),
      'heatmap' => HeatmapLayerProperties.fromJson(json),
      'background' => BackgroundLayerProperties.fromJson(json),
      _ => null,
    };

/// A feature `maplibre_gl` found, drawn by [layer], as a query answers it, or
/// `null` for one whose geometry is no GeoJSON geometry.
///
/// Its id is the one `maplibre_gl` reads alike on both platforms: a vector
/// tile's whole number, and a GeoJSON feature's as its data wrote it.
QueriedFeature? _featureOf(Object? json, MapLayer layer) {
  if (json is! Map<Object?, Object?>) return null;
  final GeoJsonGeometry geometry;
  try {
    geometry = GeoJsonGeometry.fromJson(_stringKeyed(json['geometry']));
  } on FormatException {
    return null;
  }
  final id = json['id'];
  return QueriedFeature(
    properties: _stringKeyed(json['properties']) ?? const {},
    geometry: geometry,
    layer: layer.id,
    sourceLayer: layer.sourceLayer,
    id: id is String || id is num ? id : null,
  );
}

/// [json] with its keys read as text, or `null` where it is no object.
Map<String, Object?>? _stringKeyed(Object? json) =>
    json is Map<Object?, Object?>
    ? {for (final entry in json.entries) '${entry.key}': entry.value}
    : null;

/// A layer's properties as MapLibre's style names them, handed to
/// `maplibre_gl` as they are: the members a patch states, `null` setting one
/// back to its default.
final class _StyleProperties implements LayerProperties {
  const _StyleProperties(this._members);

  final Map<String, dynamic> _members;

  @override
  Map<String, dynamic> toJson({bool skipNulls = true}) => {..._members};
}

/// One layer of the base map's style, as its document writes it.
final class _BaseLayer {
  const _BaseLayer({
    required this.id,
    required this.type,
    required this.source,
    required this.minZoom,
    required this.maxZoom,
    required this.isVisible,
    required this.textField,
  });

  final String id;
  final String type;
  final String? source;
  final double minZoom;
  final double maxZoom;
  final bool isVisible;
  final Object? textField;

  /// Whether the layer draws at [zoom]: shown, and within its zoom range.
  bool draws(double zoom) => isVisible && zoom >= minZoom && zoom < maxZoom;
}

/// The base map's style as it loaded, before the map drew anything on it:
/// its layers bottom to top, and each source's credit.
final class _BaseStyle {
  const _BaseStyle(
    this.layers,
    this._attributions,
    this._tileJsons,
    this.answeredIds,
  );

  static const _BaseStyle empty = _BaseStyle([], {}, {}, {});

  /// The style written as [json], or [empty] where it is no style document.
  factory _BaseStyle.parse(String? json) {
    if (json == null) return empty;
    final Object? document;
    try {
      document = jsonDecode(json);
    } on FormatException {
      return empty;
    }
    if (document is! Map<String, Object?>) return empty;
    final sources = document['sources'];
    final attributions = <String, String?>{
      if (sources is Map<String, Object?>)
        for (final entry in sources.entries)
          entry.key: switch (entry.value) {
            {'attribution': final String credit} when credit.isNotEmpty =>
              credit,
            _ => null,
          },
    };
    final tileJsons = <String, String>{
      if (sources is Map<String, Object?>)
        for (final entry in sources.entries)
          if (entry.value case {'url': final String address})
            entry.key: address,
    };
    final layers = <_BaseLayer>[];
    final written = document['layers'];
    if (written is List<Object?>) {
      for (final layer in written) {
        if (layer is! Map<String, Object?>) continue;
        final id = layer['id'];
        if (id is! String) continue;
        final layout = layer['layout'];
        final minZoom = layer['minzoom'];
        final maxZoom = layer['maxzoom'];
        layers.add(
          _BaseLayer(
            id: id,
            type: layer['type'] is String ? '${layer['type']}' : '',
            source: layer['source'] is String ? '${layer['source']}' : null,
            minZoom: minZoom is num ? minZoom.toDouble() : 0,
            maxZoom: maxZoom is num ? maxZoom.toDouble() : double.infinity,
            isVisible:
                layout is! Map<String, Object?> ||
                layout['visibility'] != 'none',
            textField: layout is Map<String, Object?>
                ? layout['text-field']
                : null,
          ),
        );
      }
    }
    return _BaseStyle(
      layers,
      attributions,
      tileJsons,
      answeredIdsIn([
        if (written is List<Object?>)
          for (final layer in written)
            if (layer is Map<String, Object?>)
              [layer['layout'], layer['paint']],
      ]),
    );
  }

  final List<_BaseLayer> layers;
  final Map<String, String?> _attributions;

  /// The address of the TileJSON each source names by one, by the source.
  final Map<String, String> _tileJsons;

  /// The image ids the base map's layers name that the map answers.
  final Set<String> answeredIds;

  bool holdsLayer(String id) => layers.any((layer) => layer.id == id);

  bool holdsSource(String id) => _attributions.containsKey(id);

  /// The credit the source [id] states, or `null` where it states none.
  String? attributionOf(String id) => _attributions[id];

  /// The address of the TileJSON the source [id] names, or `null` where it
  /// names none.
  String? tileJsonOf(String id) => _tileJsons[id];

  /// The label the layer [id] was written with, or `null`.
  Object? labelOf(String id) {
    for (final layer in layers) {
      if (layer.id == id) return layer.textField;
    }
    return null;
  }
}
