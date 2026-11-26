import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show CameraPose, PixelPadding, ZoomBounds, cameraForBounds;

import '../../edit/contracts/screen_projection.dart';
import '../contracts/camera_fit.dart';
import '../contracts/camera_motion.dart';
import '../contracts/camera_target.dart';
import '../contracts/credited_source.dart';
import '../contracts/map_state.dart';
import '../contracts/map_surface.dart';
import '../contracts/queried_feature.dart';
import '../contracts/symbol_label.dart';
import '../engines/map_engine.dart';
import 'scripted_frame.dart';
import 'scripted_label.dart';
import 'scripted_move.dart';
import 'scripted_source.dart';

/// A map drawn nowhere, in place of the MapLibre map the renderer draws, so
/// a test reads what `MapEngine` does with no renderer: it answers what a
/// renderer would from what the test states, records what the engine asks of
/// it, and plays what happens on a canvas, a gesture, a frame, a failed
/// request, a tile or a style loaded, which the engine tells as the renderer
/// has it tell them.
///
/// ```dart
/// final map = MapEngine(mountaya);
/// final surface = ScriptedMapSurface(map);
/// map.addLayer(MapLayer(id: 'route', type: TileLayerType.line,
///     source: 'trail', rank: 50));
/// surface.tap([120, 80], [6.86, 45.83]);
/// ```
///
/// What the map draws is the MapLibre style specification it was asked to
/// draw, read as [styleLayers] and [styleSources]. Its canvas measures in
/// logical pixels and its projection, unless the test states one, reads a
/// position as its point, a longitude an x and a latitude a y. A fit lands
/// where `cameraForBounds` frames the box on its canvas, facing north and
/// keeping the pitch the engine holds. The engine draws on it from the moment
/// it is made until another surface is.
final class ScriptedMapSurface {
  /// A surface drawing [engine] on a canvas of [canvas], `[width, height]` in
  /// logical pixels, as a renderer of [zoomLimits] would, MapLibre Native's
  /// unless the test states another's.
  ScriptedMapSurface(
    MapEngine engine, {
    this.canvas = const [800, 600],
    this.zoomLimits = const ZoomBounds(
      minZoom: nativeZoomFloor,
      maxZoom: nativeZoomCeiling,
    ),
  }) : _engine = engine {
    engine.attach(_Surface(this));
  }

  final MapEngine _engine;

  /// The renderer's own zoom limits the surface plays: the floor no window
  /// reaches under, and the ceiling a window released goes back to.
  final ZoomBounds zoomLimits;

  /// The size the map is drawn at, `[width, height]` in logical pixels.
  List<double> canvas;

  /// The projection the map is drawn through, a position read as its point
  /// unless the test states another.
  ScreenProjection projection = ScreenProjection(
    point: (position) => position,
    position: (point) => point,
  );

  /// Every feature the surface draws under any point, topmost first, of
  /// which a query answers those its layers drew.
  List<QueriedFeature> rendered = const [];

  /// The id of every layer the live style holds, or `null` for every layer
  /// the engine draws.
  List<String>? liveLayers;

  /// The id of every source the live style holds, or `null` for every source
  /// the engine holds.
  List<String>? heldSources;

  /// Every symbol layer of the base map, bottom to top, under the map's own.
  List<ScriptedLabel> baseLabels = const [];

  /// Every source of the base map, in the order its style lists them, each
  /// with the credit it states, its TileJSON's where the style states none,
  /// as a renderer reads them: what the map credits beside its own sources
  /// (`map.style.attribution`).
  List<ScriptedSource> baseSources = const [];

  /// How the surface decodes an image an elevation tile answers into its
  /// RGBA pixels, where the platform's codec would: by default it reads the
  /// bytes as the pixels themselves, so a test answers a tile with the RGBA
  /// bytes of its pixels and needs no codec, and a test of a codec's failure
  /// states one that answers `null`.
  Future<Uint8List?> Function(Uint8List bytes) decodeImage = (bytes) async =>
      bytes;

  final List<ScriptedMove> _moves = [];
  final List<ScriptedFrame> _frames = [];
  final List<List<String>> _queries = [];
  final List<String> _relabelled = [];

  /// Every camera move the engine handed the surface, in order.
  List<ScriptedMove> get moves => List.unmodifiable(_moves);

  /// Every box the engine asked the surface to frame, in order.
  List<ScriptedFrame> get frames => List.unmodifiable(_frames);

  /// The layers each point query asked the surface about, in order.
  List<List<String>> get queries => List.unmodifiable(_queries);

  /// The id of every symbol layer the engine gave a label of its own
  /// language, in order; a label put back as its style wrote it is not among
  /// them.
  List<String> get relabelled => List.unmodifiable(_relabelled);

  /// Every layer the surface was asked to draw, bottom to top, as MapLibre's
  /// style specification writes it, each with the `rank` it was placed at.
  @internal
  List<Map<String, Object?>> get styleLayers => [
    for (final layer in _engine.state.layers)
      {...layer.toStyleJson(), 'rank': layer.rank},
  ];

  /// Every source the surface was asked to draw, by its id, as MapLibre's
  /// style specification writes it.
  @internal
  Map<String, Map<String, Object?>> get styleSources => {
    for (final source in _engine.state.sources) source.id: source.toStyleJson(),
  };

  /// The base map's style document the surface was asked to load, or `null`.
  @internal
  Uri? get style => _engine.state.style;

  /// Plays a tap at [point] of the canvas, where the renderer read
  /// [position].
  void tap(List<double> point, List<double> position) {
    _engine.tapped(point, position);
  }

  /// Plays a long press, or a secondary click, at [point] of the canvas,
  /// where the renderer read [position].
  void longTap(List<double> point, List<double> position) {
    _engine.longTapped(point, position);
  }

  /// Plays a hovering pointer moving to [point] of the canvas, where the
  /// renderer read [position].
  void hover(List<double> point, List<double> position) {
    _engine.pointerMoved(point, position);
  }

  /// Plays the next frame the map draws.
  void drawFrame() {
    _engine.frameDrawn();
  }

  /// Plays a hovering pointer leaving the canvas at [point], where the
  /// renderer read [position].
  void leave(List<double> point, List<double> position) {
    _engine.pointerLeft(point, position);
  }

  /// Plays a request the renderer made for itself failing: to [url], carrying
  /// [status] where an answer carried one, for a tile of [source] where it was
  /// a tile's, and sent under a credential the client no longer sends where
  /// [superseded], a session token since replaced or a visitor's cookie since
  /// changed, as the live renderer reads the credential each request left with.
  ///
  /// A request whose credential could not be read never leaves, and [cause] is
  /// what the read threw: whatever [status] it would have met, it fails as an
  /// error carrying [cause].
  void failRequest({
    String? url,
    int? status,
    String? source,
    bool superseded = false,
    Object? cause,
  }) {
    _engine.requestFailed(
      url,
      status,
      source,
      superseded: superseded,
      cause: cause,
    );
  }

  /// Plays a tile of [source] loading.
  void loadTile(String source) {
    _engine.tileLoaded(source);
  }

  /// Plays a style loading, the base map the engine asked for last, its
  /// labels being [baseLabels] as it loads.
  void loadStyle() {
    _engine.styleLoaded();
  }

  /// Plays the document of the base map the engine asked for last not
  /// arriving, which gives the map back the base map shown
  /// (`map.basemap.replay`).
  void failStyle() {
    _engine.styleFailed();
  }

  /// Plays the reader moving the camera to [camera], where the renderer's
  /// camera came to rest.
  @internal
  void moveCamera(CameraPose camera) {
    _engine.cameraMoved(camera);
  }

  @override
  String toString() =>
      'ScriptedMapSurface(canvas: $canvas, zoomLimits: $zoomLimits)';
}

/// What the engine asks, answered from what the test states.
final class _Surface implements MapSurface {
  _Surface(this._scripted);

  final ScriptedMapSurface _scripted;

  MapEngine get _engine => _scripted._engine;

  @override
  ZoomBounds get zoomLimits => _scripted.zoomLimits;

  @override
  ScreenProjection get projection => _scripted.projection;

  @override
  void move(CameraTarget target, CameraMotion motion) {
    _scripted._moves.add(ScriptedMove(target: target, motion: motion));
  }

  @override
  CameraPose? frame(List<double> bounds, CameraFit fit, ZoomBounds window) {
    _scripted._frames.add(ScriptedFrame(bounds: bounds, fit: fit));
    final viewport = cameraForBounds(
      bounds,
      _scripted.canvas,
      window,
      padding: fit.padding ?? const PixelPadding.all(0),
      maxZoom: fit.maxZoom,
    );
    if (viewport == null) return null;
    return CameraPose(
      center: viewport.center,
      zoom: viewport.zoom,
      pitch: _engine.state.camera.pitch,
      bearing: 0,
    );
  }

  @override
  bool holdsLayer(String id) =>
      _scripted.liveLayers?.contains(id) ??
      _engine.state.layers.any((layer) => layer.id == id);

  @override
  bool holdsSource(String id) =>
      _scripted.heldSources?.contains(id) ??
      _engine.state.sources.any((source) => source.id == id);

  @override
  List<QueriedFeature> renderedFeatures(
    List<double> point,
    List<String> layers,
  ) {
    _scripted._queries.add(layers);
    return [
      for (final feature in _scripted.rendered)
        if (layers.contains(feature.layer)) feature,
    ];
  }

  @override
  Future<List<QueriedFeature>> queryRenderedFeatures(
    List<double> point,
    List<String> layers,
  ) async => renderedFeatures(point, layers);

  @override
  List<SymbolLabel> get symbolLabels => [
    for (final label in _scripted.baseLabels)
      SymbolLabel(label.id, label.textField),
    for (final layer in _engine.state.layers)
      if (layer.type == tile_schema.TileLayerType.symbol &&
          layer.layout.containsKey('text-field'))
        SymbolLabel(layer.id, layer.layout['text-field']),
  ];

  @override
  void relabel(String id, Object? label) {
    if (label != null) _scripted._relabelled.add(id);
  }

  @override
  List<CreditedSource> get baseSources => [
    for (final source in _scripted.baseSources)
      CreditedSource(source.attribution, isDrawn: source.isDrawn),
  ];

  @override
  Future<Uint8List?> decodeImage(Uint8List bytes) =>
      _scripted.decodeImage(bytes);
}
