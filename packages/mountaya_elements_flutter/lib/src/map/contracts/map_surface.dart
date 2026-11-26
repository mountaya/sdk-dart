import 'dart:typed_data';

import 'package:mountaya_geo/mountaya_geo.dart' show CameraPose, ZoomBounds;

import '../../edit/contracts/screen_projection.dart';
import 'camera_fit.dart';
import 'camera_motion.dart';
import 'camera_target.dart';
import 'credited_source.dart';
import 'queried_feature.dart';
import 'symbol_label.dart';

/// What a map engine asks of whatever draws it: MapLibre's map behind the
/// renderer, or `ScriptedMapSurface`, which a test scripts.
///
/// It reads the canvas the map is drawn on and moves its camera; every rule of
/// the map is the engine's, which hands a surface what to do and reads back
/// what only a renderer knows.
///
/// What the map draws, its style, its sources, its layers and its markers, a
/// surface reads off the engine's state as each frame begins, every change of
/// a frame sent together. A surface tells the engine what happens on it, a
/// gesture, a frame, a failed request, a tile or a style loaded and a camera
/// at rest, through the engine's own methods for it. It is driven from the
/// isolate the engine is.
abstract interface class MapSurface {
  /// The renderer's own zoom limits: the floor under which a window may not
  /// reach and to which a released floor goes back, and the ceiling a
  /// released ceiling goes back to.
  ZoomBounds get zoomLimits;

  /// The renderer's projection as the map is drawn, from a position to the
  /// point of the canvas it is drawn at, in logical pixels, and back.
  ScreenProjection get projection;

  /// Moves the camera to the members [target] states by [motion], keeping
  /// every other member where the camera has it.
  void move(CameraTarget target, CameraMotion motion);

  /// Fits the camera to [bounds], a box in canonical form, with [fit], within
  /// [window], as `cameraForBounds` fits one on the canvas, facing north and
  /// keeping its pitch, and answers the camera it moves to, or `null` where
  /// the canvas leaves no room.
  CameraPose? frame(List<double> bounds, CameraFit fit, ZoomBounds window);

  /// Whether the live style holds the layer [id].
  bool holdsLayer(String id);

  /// Whether the live style holds the source [id].
  bool holdsSource(String id);

  /// The features the layers [layers] drew at [point] of the canvas, topmost
  /// first, each once per layer that drew it, as the surface holds them now:
  /// a renderer that answers its queries later holds those it read ahead.
  List<QueriedFeature> renderedFeatures(
    List<double> point,
    List<String> layers,
  );

  /// The features the layers [layers] drew at [point] of the canvas, topmost
  /// first, each once per layer that drew it, read from the renderer now and
  /// answered once it answers.
  Future<List<QueriedFeature>> queryRenderedFeatures(
    List<double> point,
    List<String> layers,
  );

  /// The label of every symbol layer the live style holds, as its style wrote
  /// it, bottom to top, the map's own included.
  List<SymbolLabel> get symbolLabels;

  /// Sets the label of the symbol layer [id] to [label], or back to the one
  /// its style wrote where [label] is `null`.
  void relabel(String id, Object? label);

  /// Every source of the base map's style the map credits, in the order the
  /// renderer reads them, and whether a layer draws it at the camera's zoom.
  List<CreditedSource> get baseSources;

  /// The pixels of an image's [bytes], a WebP or a PNG an elevation tile
  /// answers, decoded by the platform's own codec: RGBA, four bytes a pixel,
  /// row by row from the top, or `null` where the codec cannot read them
  /// (`terrainFromElevationTiles`).
  Future<Uint8List?> decodeImage(Uint8List bytes);
}
