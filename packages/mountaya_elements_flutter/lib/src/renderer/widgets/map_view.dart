import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show
        CameraMoveReason,
        CameraPosition,
        CameraTargetBounds,
        LatLng,
        MapLibreMap,
        MapLibreMapController,
        MapLibrePlatform,
        MinMaxZoomPreference;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/map_marker.dart';
import '../../map/contracts/map_readout.dart';
import '../../map/contracts/map_state.dart';
import '../../map/contracts/map_tap.dart';
import '../../map/contracts/shown_map.dart';
import '../../map/engines/map_engine.dart';
import '../../map/testing/scripted_map_surface.dart';
import '../../seams/engines/device_geolocation.dart';
import '../../seams/engines/device_link_opener.dart';
import '../../seams/engines/device_time_zone.dart';
import '../engines/map_libre_surface.dart';
import '../rules/camera_limits.dart';
import '../rules/clear_of_frame.dart';
import '../rules/credit_text.dart';
import '../rules/marker_label_origin.dart';
import '../rules/readout_origin.dart';
import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import '../rules/watermark_frame.dart';
import 'control_button.dart';
import 'glyph.dart';
import 'map_readout_card.dart';
import 'map_state_builder.dart';
import 'map_watermark.dart';
import 'mountaya_scope.dart';
import 'panel_popup.dart';
import 'safe_area_builder.dart';
import 'tap_target.dart';

/// How far past a marker's point its label starts, in logical pixels: past
/// the pin, toward the end the text runs to.
const double _calloutOffset = 18;

/// The room between the credits and the edges of the map's safe area, in
/// logical pixels.
const double _creditsInset = 8;

/// The widest the credits' sheet is drawn, in logical pixels.
const double _creditsMaxWidth = 320;

/// What separates two credits in the text the credits' sheet is drawn from:
/// a character no credit writes.
const String _creditBreak = '\u0000';

/// A map, over MapLibre Native through `maplibre_gl`: it draws the state a
/// `MapEngine` holds, its base map, its camera held to its zoom window and
/// pan lock, its labels, every source and layer above the base map in the
/// order the one layer registry ranks them, and the markers above them, and
/// tells the engine what happens on it (SPEC.md section 8).
///
/// ```dart
/// final class TrailMap extends StatefulWidget {
///   const TrailMap({super.key, required this.mountaya});
///   final Mountaya mountaya;
///   @override
///   State<TrailMap> createState() => _TrailMapState();
/// }
///
/// final class _TrailMapState extends State<TrailMap> {
///   late final MapEngine map = MapEngine(widget.mountaya);
///
///   @override
///   void initState() {
///     super.initState();
///     map.setTerrain();
///   }
///
///   @override
///   void dispose() {
///     map.close();
///     super.dispose();
///   }
///
///   @override
///   Widget build(BuildContext context) => MapView(engine: map);
/// }
/// ```
///
/// The engine is the app's: the view draws it for as long as it stands, and
/// never closes it. A view handed another engine draws a new map for it and
/// asks that engine for its organization.
///
/// The map's own requests, for its style, its tiles, its sprites and its
/// glyphs, carry the engine's client's credential, its language and
/// `X-Mountaya-Client` where they go to the Tile API, and nothing where they
/// go to any other host, beside the headers of the engine's own
/// `requestRules`: the map is built on an empty style, MapLibre's request
/// hook, which the plugin's native side holds for the process, is handed the
/// rules, and only then is the engine's style asked for. The rules are
/// handed over again as the client's credential changes, as each style is
/// asked for and as the Tile API refuses one the client no longer holds, and
/// a redirect is given the rules of its own address alone. Every live map
/// holds the hook with its own rules, and a request is given those of the
/// map shown last among the maps whose rules find its address. The hook is
/// MapLibre's one slot for it, so an app sets none of `maplibre_gl`'s HTTP
/// settings, `setHttpHeaders`, `setCustomHeaders` or its request limits,
/// which would take the hook off until the next map is shown; an app with an
/// HTTP client of its own hands it to the plugin's native side, and the last
/// map to go gives MapLibre back what it fetched with before. The requests
/// are MapLibre's, made by its own loader on its own schedule (SPEC.md
/// section 11), and what the hook hears of them that this map claims, a
/// failed request, a refusal of access, a tile of the engine's own received
/// and a style that did not arrive, is told to the engine, which tells the
/// first two through its `events`.
///
/// [onReady] is handed `maplibre_gl`'s own controller once the engine's
/// first style is drawn, which is how an app reaches what this view does not
/// wrap. [onTap] is handed each tap on the map the engine tells, the place
/// tapped and the marker it fell on, whose label the view then shows beside
/// it; a tap while the engine places a waypoint places it instead, and is
/// told to no handler. Every other thing that happens on the map, a long
/// press, the features a tap lands on and those a hovering pointer is over,
/// is told by the engine's `events()`, and the view asks MapLibre for the
/// features under a hovering pointer only while something listens to them,
/// its own taps read apart. [onCameraChanged] is handed the camera
/// each time it comes to rest, after the reader moved it or the app did.
///
/// The camera is held to the engine's zoom window and pan lock: what the
/// screen shows stays within the lock, the bounds the camera's target is held
/// within narrowed by how far the screen reaches from it at the zoom, bearing
/// and pitch it stands at (`panLockTargetBounds`), and the window's floor
/// raised to the zoom at which the screen fits within the lock
/// (`panLockMinZoom`), as both native SDKs hold it.
///
/// A camera move a control starts on the engine, a zoom step, a reset of
/// north, a fix framed and the ease into a specification's zooms, lands at
/// once where `MediaQuery.disableAnimationsOf` says the reader turned
/// animations off, which the view tells the engine as it builds.
///
/// Its credit button opens a sheet of what the engine credits, Mountaya
/// first, each credit's link opening in the app the device opens a link in,
/// a credit linking only to a web address; the sheet is a popup
/// (`PanelPopup`) that Escape and the platform's back close. Where the app
/// gave the engine no geolocation of its own, `MapEngine(geolocation:)`, the
/// view hands it the device's location services, `DeviceGeolocation`, which
/// a locate reads without ever asking for access. Its markers are drawn in
/// the tokens of the `MountayaScope`
/// scope around it: a marker naming no colour, and the waypoint being placed,
/// in the `accent`. The label of a marker tapped is the SDK's own interface,
/// drawn above the watermark and never over it: it stands past its pin toward
/// the end the text runs to, to its right in a left-to-right layout and to its
/// left in a right-to-left one, keeps to the safe area, and is moved clear of
/// the mark's frame by the smallest move, as the readout is
/// (`markerLabelOrigin`).
///
/// As it first draws the map, and again for each engine it is handed, the
/// view asks the engine for its organization (`MapEngine.loadOrganization`),
/// read once per publishable key and Map Studio API origin and shared by
/// every map of that key and origin. It draws the Mountaya watermark over the
/// map's canvas and under its popups, in the top-left corner of the map's
/// safe area as the reader sees it, whichever way the text runs, the part the
/// device leaves visible, so a map drawn full bleed
/// outside a `SafeArea` shows it below the status bar and any cutout: once
/// the read answers that the organization holds no white label, fails, or
/// waits one attempt's time budget with no answer, and at once for a client
/// holding no publishable key, a press opening Mountaya's site in the
/// device's browser; nothing the view takes hides it. The watermark is all
/// the view reads off the organization. MapLibre's own snapshot, which an
/// app reaches through the controller [onReady] hands, records the canvas
/// alone, without the mark.
///
/// The safe area is the insets the operating system reports, the view's own
/// `viewPadding`, which no `MediaQuery` above the map rewrites and the keyboard
/// does not shrink, met with where the map stands in the window, which the
/// view reads again after every frame that moves it, by a scroll view, a sheet
/// or a transform as by a layout.
/// What the view lays over the map keeps to it and clear of the mark's frame,
/// which it holds from the first draw, while the read waits too, and releases
/// once the read answers that the organization holds white label
/// (`isWatermarkKeptClear`): the tapped marker's label, the readout and the
/// credits. The view tells the engine where it laid the map out and its safe
/// area, so a `MapControls` laid over the map keeps to the same safe area and
/// the same frame, wherever the app lays the stack out.
///
/// A right-click or a long press opens a readout of the point, `MapReadout`,
/// unless [readout] is false: the point of interest, the classic overlay's
/// band, the terrain read off the elevation tiles at the detail zoom, the
/// coordinates with a copy action and the zone, written in the scope's words
/// and the SDK's default units in the scope's language, a moment in the
/// device's own time zone, which the view reads as it stands and afresh as
/// each readout opens. A row whose moment cannot be written, before the first
/// read answers, where the device names no zone or where the tz database
/// holds none of that name, is left out, never written in UTC. Its card
/// stands with its top-left corner at the point, flipped left or up to stay
/// inside the safe area, then moved clear of the frame by the smallest move,
/// the map's edge cutting what of it cannot stand inside; a camera move and a
/// tap close it.
///
/// Where no MapLibre platform is registered, as under `flutter test` on the
/// host, the view draws no map and the engine draws on a
/// `ScriptedMapSurface` instead, so a widget test of an app runs with no
/// device.
final class MapView extends StatefulWidget {
  /// A view drawing [engine]'s map.
  const MapView({
    super.key,
    required this.engine,
    this.onReady,
    this.onTap,
    this.onCameraChanged,
    this.readout = true,
  });

  /// The map to draw, the app's to build and to close.
  final MapEngine engine;

  /// Whether a right-click or a long press opens the readout of the point, true
  /// unless the app turns it off.
  ///
  /// The press is told to the engine's listeners either way.
  final bool readout;

  /// Called with `maplibre_gl`'s controller once the engine's first style is
  /// drawn.
  final void Function(MapLibreMapController controller)? onReady;

  /// Called with each tap on the map that no edit takes.
  final void Function(MapTap tap)? onTap;

  /// Called with the camera each time it comes to rest.
  final void Function(CameraPose camera)? onCameraChanged;

  @override
  State<MapView> createState() => _MapViewState();
}

final class _MapViewState extends State<MapView> {
  final FocusNode _creditsFocus = FocusNode(debugLabel: 'MapView.credits');
  MapLibreSurface? _surface;
  ScriptedMapSurface? _scripted;
  StreamSubscription<MapTap>? _taps;
  StreamSubscription<MapState>? _states;
  String? _calloutMarker;
  bool _isCreditsOpen = false;

  /// Where the view laid the map out in the window and its safe area, as last
  /// measured, or `null` before the first measure.
  ShownMap? _placed;

  /// The readout open as the view last read the engine's state.
  MapReadout? _readout;

  /// The device's time zone as the view last read it, the one every moment
  /// of the readout is written in, or `null` until the first read answers
  /// and wherever the device names none.
  String? _timeZone;

  @override
  void initState() {
    super.initState();
    unawaited(_readTimeZone());
    _start(widget.engine);
  }

  @override
  void didUpdateWidget(MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.engine, widget.engine)) {
      _stop(oldWidget.engine);
      _start(widget.engine);
    } else if (oldWidget.readout != widget.readout) {
      widget.engine.isReadoutOn = widget.readout;
    }
  }

  @override
  void dispose() {
    _stop(widget.engine);
    _creditsFocus.dispose();
    super.dispose();
  }

  void _start(MapEngine engine) {
    // A locate reads the app's geolocation where it handed the engine one,
    // and the device's otherwise.
    engine.deviceGeolocation ??= DeviceGeolocation();
    engine.isReadoutOn = widget.readout;
    // The organization is read as the map is first drawn, once per key and
    // origin for every map of the process; a failed read is the engine's to
    // report, and leaves the watermark drawn.
    engine.loadOrganization().ignore();
    if (MapLibrePlatform.isRegistered) {
      _surface = MapLibreSurface(engine)
        ..onReady = (controller) => widget.onReady?.call(controller);
    } else {
      _scripted = ScriptedMapSurface(engine);
    }
    // The view reads its taps apart from the engine's events, so that its
    // own listening never has the renderer read the features under a hover.
    _taps = engine.taps.listen(_tapped);
    _readout = engine.state.readout;
    _states = engine.subscribe().listen(_stateChanged);
    // A map handed in place of another is told where the view stands at once.
    if (_placed case final placed?) engine.shown(placed);
  }

  void _stop(MapEngine engine) {
    unawaited(_taps?.cancel());
    _taps = null;
    unawaited(_states?.cancel());
    _states = null;
    _surface?.close();
    _surface = null;
    _scripted = null;
    _calloutMarker = null;
    _readout = null;
    // The view lets go of the place it told, never one another view of the
    // same engine told since.
    if (_placed case final placed? when engine.shownMap == placed) {
      engine.shown(null);
    }
  }

  /// Tells the engine where the view laid the map out, [box] in the window,
  /// and its safe area, [safeArea] in the map, each time a measure moves
  /// either.
  void _measured(Rect box, Rect safeArea) {
    final placed = ShownMap(
      left: box.left,
      top: box.top,
      width: box.width,
      height: box.height,
      safeArea: PixelPadding(
        top: safeArea.top,
        right: box.width - safeArea.right,
        bottom: box.height - safeArea.bottom,
        left: safeArea.left,
      ),
    );
    _placed = placed;
    widget.engine.shown(placed);
  }

  /// Reads the device's time zone again as each readout opens, since a
  /// traveller crosses zones and the device moves its clock with them.
  void _stateChanged(MapState state) {
    final readout = state.readout;
    if (identical(readout, _readout)) return;
    _readout = readout;
    if (readout != null) unawaited(_readTimeZone());
  }

  /// Reads the device's time zone, `deviceTimeZone()`, which throws nothing:
  /// none where the device names none, so the readout writes no moment rather
  /// than one in a zone that is not the device's.
  Future<void> _readTimeZone() async {
    final zone = await deviceTimeZone();
    if (!mounted || zone == _timeZone) return;
    setState(() => _timeZone = zone);
  }

  /// Reads a tap the engine told: it is handed to [MapView.onTap], the label
  /// of the marker it fell on shown beside it, and a tap anywhere else takes
  /// the label off.
  void _tapped(MapTap tap) {
    if (!mounted) return;
    final marker = _markerOf(tap.marker);
    setState(() => _calloutMarker = marker?.label == null ? null : marker?.id);
    widget.onTap?.call(tap);
  }

  MapMarker? _markerOf(String? id) {
    if (id == null) return null;
    for (final marker in widget.engine.state.markers.reversed) {
      if (marker.id == id) return marker;
    }
    return null;
  }

  void _idle() {
    final pose = _surface?.cameraIdle();
    if (pose != null) widget.onCameraChanged?.call(pose);
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    engine.reducesMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final surface = _surface;
    if (surface != null) {
      surface
        ..accent = themeTokenValue(tokens.accent, scheme)
        ..pixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.isFinite) {
          surface?.canvas = size;
          _scripted?.canvas = [size.width, size.height];
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            if (surface != null)
              _LiveMap(engine: engine, surface: surface, onIdle: _idle)
            else
              const SizedBox.expand(),
            // What the map lays over its canvas keeps to its safe area, the
            // part of the map the device leaves visible, and clear of the
            // watermark's frame while the read of its organization holds it.
            SafeAreaBuilder(
              onMeasured: _measured,
              builder: (context, safeArea) => MapStateBuilder<bool>(
                map: engine,
                select: (state) => isWatermarkKeptClear(
                  state.organizationRead,
                  whiteLabel: state.organization?.white_label ?? false,
                ),
                builder: (context, isKeptClear) {
                  final frame = isKeptClear ?? true
                      ? watermarkFrame(safeArea.topLeft)
                      : null;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      _Watermark(engine: engine, corner: safeArea.topLeft),
                      if (_calloutMarker case final id?)
                        _Callout(
                          engine: engine,
                          surface: surface,
                          markerId: id,
                          canvas: size,
                          safeArea: safeArea,
                          keepClear: frame,
                          tokens: tokens,
                          scheme: scheme,
                        ),
                      CustomSingleChildLayout(
                        delegate: _CreditsPlacement(
                          safeArea: safeArea,
                          keepClear: frame,
                        ),
                        child: _Credits(
                          engine: engine,
                          tokens: tokens,
                          scheme: scheme,
                          isOpen: _isCreditsOpen,
                          onToggled: () =>
                              setState(() => _isCreditsOpen = !_isCreditsOpen),
                          onClosed: () =>
                              setState(() => _isCreditsOpen = false),
                          focusNode: _creditsFocus,
                        ),
                      ),
                      _ReadoutLayer(
                        engine: engine,
                        safeArea: safeArea,
                        keepClear: frame,
                        timeZone: _timeZone,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The layout that places the credits in the bottom-right corner of the
/// map's safe area, [_creditsInset] inside its edges, offered no more than
/// the room inside them, and moved clear of the watermark's frame by the
/// smallest move where its sheet, open on a short map, would reach over it
/// (`clearOfFrame`).
final class _CreditsPlacement extends SingleChildLayoutDelegate {
  const _CreditsPlacement({required this.safeArea, required this.keepClear});

  /// The map's safe area, which the credits keep to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null`.
  final Rect? keepClear;

  Rect get _room => safeArea.deflate(_creditsInset);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(math.max(0, _room.width), math.max(0, _room.height)),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final room = _room;
    final origin = Offset(
      room.right - childSize.width,
      room.bottom - childSize.height,
    );
    final frame = keepClear;
    if (frame == null) return origin;
    return clearOfFrame(
      origin,
      size: childSize,
      frame: frame.inflate(_creditsInset),
      bounds: room,
    );
  }

  @override
  bool shouldRelayout(_CreditsPlacement oldDelegate) =>
      safeArea != oldDelegate.safeArea || keepClear != oldDelegate.keepClear;
}

/// A live map over `maplibre_gl`'s, the camera held to the limits the engine and the screen
/// leave it, a hovering pointer told to the surface.
final class _LiveMap extends StatelessWidget {
  const _LiveMap({
    required this.engine,
    required this.surface,
    required this.onIdle,
  });

  /// The engine the map draws.
  final MapEngine engine;

  /// The surface the renderer draws the engine's state through.
  final MapLibreSurface surface;

  /// Called each time the camera comes to rest.
  final VoidCallback onIdle;

  @override
  Widget build(BuildContext context) {
    final camera = engine.state.camera;
    return _CameraLimits(
      engine: engine,
      surface: surface,
      builder: (context, limits) {
        return MouseRegion(
          opaque: false,
          onHover: (event) =>
              surface.hover([event.localPosition.dx, event.localPosition.dy]),
          onExit: (event) =>
              surface.leave([event.localPosition.dx, event.localPosition.dy]),
          child: MapLibreMap(
            key: ObjectKey(surface),
            initialCameraPosition: CameraPosition(
              target: LatLng(
                camera.center.length > 1 ? camera.center[1] : 0,
                camera.center.isNotEmpty ? camera.center[0] : 0,
              ),
              zoom: camera.zoom,
              bearing: camera.bearing,
              tilt: camera.pitch,
            ),
            styleString: emptyMapStyle,
            onMapCreated: surface.connect,
            onStyleLoadedCallback: surface.styleLoaded,
            onCameraIdle: onIdle,
            onCameraMoveStarted: (reason) => surface.cameraMoveStarted(
              isGesture: reason == CameraMoveReason.gesture,
            ),
            onCameraMove: (_) => surface.cameraMoving(),
            onMapIdle: surface.mapIdle,
            onMapClick: (point, position) => surface.tap(
              [point.x, point.y],
              [position.longitude, position.latitude],
            ),
            onMapLongClick: (point, position) => surface.longTap(
              [point.x, point.y],
              [position.longitude, position.latitude],
            ),
            trackCameraPosition: true,
            minMaxZoomPreference: limits.zoom,
            cameraTargetBounds: limits.target,
            compassEnabled: false,
            attributionEnabled: false,
            annotationOrder: const [],
            featureTapsTriggersMapClick: true,
          ),
        );
      },
    );
  }
}

/// The watermark, above the map's canvas and beneath its popups, as the read of
/// its organization decides it, in the scope's language, placed from the
/// top-left corner of the map's safe area.
///
/// It is drawn once and costs no work a frame: it changes only as the read
/// answers and as the safe area moves.
final class _Watermark extends StatelessWidget {
  const _Watermark({required this.engine, required this.corner});

  /// The map whose organization's read decides the mark.
  final MapEngine engine;

  /// The top-left corner of the map's safe area, in the map's logical pixels.
  final Offset corner;

  @override
  Widget build(BuildContext context) =>
      MapStateBuilder<(OrganizationRead, bool)>(
        map: engine,
        select: (state) =>
            (state.organizationRead, state.organization?.white_label ?? false),
        builder: (context, read) {
          final mark = read == null
              ? null
              : organizationWatermark(
                  read.$1,
                  whiteLabel: read.$2,
                  language: MountayaScope.of(context).language,
                );
          if (mark == null) return const SizedBox.shrink();
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [MapWatermark(mark: mark, corner: corner)],
          );
        },
      );
}

/// The readout open, anchored at the point it was pressed at, held inside
/// the map's safe area on both axes and clear of the watermark's frame
/// (`readoutOrigin`), in the SDK's default units in the scope's language and
/// the device's time zone.
final class _ReadoutLayer extends StatelessWidget {
  const _ReadoutLayer({
    required this.engine,
    required this.safeArea,
    required this.keepClear,
    required this.timeZone,
  });

  /// The map the readout is open on.
  final MapEngine engine;

  /// The map's safe area, which the readout is held inside.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, which the readout
  /// never lays over, or `null`.
  final Rect? keepClear;

  /// The device's time zone as the view read it last, or `null` before it
  /// is known and where the device names none.
  final String? timeZone;

  @override
  Widget build(BuildContext context) =>
      MapStateBuilder<(MapReadout?, DateTime?)>(
        map: engine,
        select: (state) => (state.readout, state.instant),
        builder: (context, selected) {
          final (readout, instant) = selected ?? (null, null);
          if (readout == null || readout.point.length < 2) {
            return const SizedBox.shrink();
          }
          final units = UnitPreferences(
            language: MountayaScope.of(context).language,
          );
          // The card is measured before it is placed, so it is held inside the
          // safe area on both axes and moved clear of the watermark's frame in
          // one layout. The map's edge cuts a card taller than the room it
          // opens in: a `Stack` cuts only a positioned child, and the layout
          // fills the map's box, so the clip is its own.
          return ClipRect(
            child: CustomSingleChildLayout(
              delegate: _ReadoutPlacement(
                point: Offset(readout.point[0], readout.point[1]),
                safeArea: safeArea,
                keepClear: keepClear,
              ),
              child: MapReadoutCard(
                readout: readout,
                instant: instant,
                timeZone: timeZone,
                units: units,
              ),
            ),
          );
        },
      );
}

/// The layout that places the readout's card, `ElementLayout.readoutWidth`
/// wide and as tall as its rows, where `readoutOrigin` places it on the map:
/// a card taller than the room it is placed in is cut by the map's edge
/// rather than squeezed.
final class _ReadoutPlacement extends SingleChildLayoutDelegate {
  const _ReadoutPlacement({
    required this.point,
    required this.safeArea,
    required this.keepClear,
  });

  /// Where the readout was pressed, in the map's logical pixels.
  final Offset point;

  /// The map's safe area, which the card keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null`.
  final Rect? keepClear;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints(maxWidth: ElementLayout.readoutWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) => readoutOrigin(
    point: point,
    card: childSize,
    bounds: safeArea,
    keepClear: keepClear,
  );

  @override
  bool shouldRelayout(_ReadoutPlacement oldDelegate) =>
      point != oldDelegate.point ||
      safeArea != oldDelegate.safeArea ||
      keepClear != oldDelegate.keepClear;
}

/// The label of the marker last tapped, beside it, following the camera, in
/// the map's safe area and clear of the watermark's frame.
final class _Callout extends StatelessWidget {
  const _Callout({
    required this.engine,
    required this.surface,
    required this.markerId,
    required this.canvas,
    required this.safeArea,
    required this.keepClear,
    required this.tokens,
    required this.scheme,
  });

  /// The map the marker stands on.
  final MapEngine engine;

  /// The live surface, whose moves the label follows, or `null` on a scripted one.
  final MapLibreSurface? surface;

  /// The id of the marker last tapped.
  final String markerId;

  /// The map's size, outside which a marker's label is not drawn.
  final Size canvas;

  /// The map's safe area, which the label keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, which the label
  /// never lays over, or `null`.
  final Rect? keepClear;

  /// The tokens the label is drawn in.
  final ElementTokens tokens;

  /// The scheme the tokens are read under.
  final ThemeScheme scheme;

  @override
  Widget build(BuildContext context) {
    final surface = this.surface;
    final callout = MapStateBuilder<MapMarker?>(
      map: engine,
      select: (state) {
        for (final marker in state.markers.reversed) {
          if (marker.id == markerId) return marker;
        }
        return null;
      },
      builder: (context, marker) {
        if (surface == null) {
          return _PlacedLabel(
            engine: engine,
            marker: marker,
            canvas: canvas,
            safeArea: safeArea,
            keepClear: keepClear,
            tokens: tokens,
            scheme: scheme,
          );
        }
        return ValueListenableBuilder<int>(
          valueListenable: surface.moves,
          builder: (context, _, _) => _PlacedLabel(
            engine: engine,
            marker: marker,
            canvas: canvas,
            safeArea: safeArea,
            keepClear: keepClear,
            tokens: tokens,
            scheme: scheme,
          ),
        );
      },
    );
    return IgnorePointer(child: callout);
  }
}

/// A marker's label placed beside its point as the camera stands, inside the
/// map's safe area and clear of the watermark's frame (`markerLabelOrigin`),
/// or nothing where the marker has no label or its point is off the map.
final class _PlacedLabel extends StatelessWidget {
  const _PlacedLabel({
    required this.engine,
    required this.marker,
    required this.canvas,
    required this.safeArea,
    required this.keepClear,
    required this.tokens,
    required this.scheme,
  });

  /// The map the marker stands on.
  final MapEngine engine;

  /// The marker labelled, or `null` where the map holds it no more.
  final MapMarker? marker;

  /// The map's size, outside which the label is not drawn.
  final Size canvas;

  /// The map's safe area, which the label keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null`.
  final Rect? keepClear;

  /// The tokens the label is drawn in.
  final ElementTokens tokens;

  /// The scheme the tokens are read under.
  final ThemeScheme scheme;

  @override
  Widget build(BuildContext context) {
    final marker = this.marker;
    final label = marker?.label;
    if (marker == null || label == null) return const SizedBox.shrink();
    final projected = engine.project(marker.position);
    if (projected.length < 2 ||
        !projected[0].isFinite ||
        !projected[1].isFinite) {
      return const SizedBox.shrink();
    }
    final point = Offset(projected[0], projected[1]);
    if (!(Offset.zero & canvas).contains(point)) return const SizedBox.shrink();
    // The label is measured before it is placed, so it stands past the pin,
    // inside the safe area and clear of the frame in one layout.
    return CustomSingleChildLayout(
      delegate: _LabelPlacement(
        point: point,
        isRightToLeft: Directionality.maybeOf(context) == TextDirection.rtl,
        safeArea: safeArea,
        keepClear: keepClear,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokenColor(tokens.tooltipBg, scheme),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              color: tokenColor(tokens.tooltipFg, scheme),
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

/// The layout that places a marker's label where `markerLabelOrigin` places
/// it: past its pin toward the end the text runs to, offered no more than the
/// safe area's size, inside it and clear of the watermark's frame.
final class _LabelPlacement extends SingleChildLayoutDelegate {
  const _LabelPlacement({
    required this.point,
    required this.isRightToLeft,
    required this.safeArea,
    required this.keepClear,
  });

  /// The marker's point, in the map's logical pixels.
  final Offset point;

  /// Whether the label's text runs right to left, so it stands left of the
  /// pin.
  final bool isRightToLeft;

  /// The map's safe area, which the label keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null`.
  final Rect? keepClear;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(math.max(0, safeArea.width), math.max(0, safeArea.height)),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => markerLabelOrigin(
    point: point,
    label: childSize,
    offset: _calloutOffset,
    isRightToLeft: isRightToLeft,
    bounds: safeArea,
    keepClear: keepClear,
  );

  @override
  bool shouldRelayout(_LabelPlacement oldDelegate) =>
      point != oldDelegate.point ||
      isRightToLeft != oldDelegate.isRightToLeft ||
      safeArea != oldDelegate.safeArea ||
      keepClear != oldDelegate.keepClear;
}

/// The credit button and, while it is open, the sheet of what the engine
/// credits above it, Mountaya first.
///
/// Both draw the credits as one selection of the map's state reads them, so
/// the button's label and the sheet's rows never disagree, and both follow a
/// source, a layer or a zoom that changes what the map credits.
final class _Credits extends StatelessWidget {
  const _Credits({
    required this.engine,
    required this.tokens,
    required this.scheme,
    required this.isOpen,
    required this.onToggled,
    required this.onClosed,
    required this.focusNode,
  });

  /// The map whose credits are listed.
  final MapEngine engine;

  /// The tokens the button and the sheet are drawn in.
  final ElementTokens tokens;

  /// The scheme the tokens are read under.
  final ThemeScheme scheme;

  /// Whether the sheet is open.
  final bool isOpen;

  /// Called on each press of the button, which opens or closes the sheet.
  final VoidCallback onToggled;

  /// Called where Escape or the platform's back asks the sheet to close.
  final VoidCallback onClosed;

  /// The button's focus, which the sheet hands back as it closes.
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) => MapStateBuilder<String>(
    map: engine,
    select: (_) => engine.credits.join(_creditBreak),
    builder: (context, joined) {
      final credits = joined == null || joined.isEmpty
          ? const <String>[]
          : joined.split(_creditBreak);
      final scope = MountayaScope.of(context);
      final named = credits.map(creditText).join(', ');
      final button = ControlButton(
        label: isOpen ? scope.word('controls.close') : named,
        onTap: onToggled,
        isHeld: isOpen,
        focusNode: focusNode,
        face: (color) => Glyph(
          name: isOpen ? 'close' : 'info',
          set: scope.controlGlyphs,
          size: 16,
          color: color,
        ),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isOpen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PanelPopup(
                label: named,
                onClosed: onClosed,
                returnFocus: focusNode,
                child: _CreditsSheet(
                  credits: credits,
                  tokens: tokens,
                  scheme: scheme,
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: tokenColor(tokens.controlBg, scheme),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: button,
          ),
        ],
      );
    },
  );
}

/// The camera's limits `maplibre_gl` is handed for a live map: the zoom
/// window, its floor raised to the zoom at which the screen fits within the
/// pan lock, and the bounds the lock leaves the camera's target at the camera
/// shown, read again as the camera moves and as the engine's window or lock
/// changes, and handed to [builder] only where they changed.
final class _CameraLimits extends StatefulWidget {
  const _CameraLimits({
    required this.engine,
    required this.surface,
    required this.builder,
  });

  final MapEngine engine;
  final MapLibreSurface surface;
  final Widget Function(
    BuildContext context,
    ({MinMaxZoomPreference zoom, CameraTargetBounds target}) limits,
  )
  builder;

  @override
  State<_CameraLimits> createState() => _CameraLimitsState();
}

final class _CameraLimitsState extends State<_CameraLimits> {
  StreamSubscription<MapState>? _states;
  ({MinMaxZoomPreference zoom, CameraTargetBounds target})? _limits;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_CameraLimits oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.engine, widget.engine) ||
        !identical(oldWidget.surface, widget.surface)) {
      _release(oldWidget);
      _follow();
    }
  }

  @override
  void dispose() {
    _release(widget);
    super.dispose();
  }

  void _follow() {
    _states = widget.engine.subscribe().listen((_) => _changed());
    widget.surface.moves.addListener(_changed);
  }

  void _release(_CameraLimits from) {
    final states = _states;
    _states = null;
    if (states != null) unawaited(states.cancel());
    from.surface.moves.removeListener(_changed);
  }

  /// The limits the engine's window and lock leave at the camera shown, on
  /// the canvas the map is drawn at (`cameraLimits`).
  ({MinMaxZoomPreference zoom, CameraTargetBounds target}) _read() {
    final state = widget.engine.state;
    return cameraLimits(
      state.zoomBounds,
      state.maxBounds,
      widget.surface.shownCamera,
      widget.surface.canvas,
    );
  }

  void _changed() {
    if (!mounted) return;
    if (_read() == _limits) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final limits = _read();
    _limits = limits;
    return widget.builder(context, limits);
  }
}

/// The sheet the credit button opens: a row per credit, in the order the
/// engine credits them, each titled with the text its markup shows, and a
/// link opening its address in the app the device opens a link in where the
/// markup names a web address, pressed by a tap or by Enter or Space from a
/// hardware keyboard, each row the touch target high.
final class _CreditsSheet extends StatelessWidget {
  const _CreditsSheet({
    required this.credits,
    required this.tokens,
    required this.scheme,
  });

  final List<String> credits;
  final ElementTokens tokens;
  final ThemeScheme scheme;

  @override
  Widget build(BuildContext context) {
    final accent = tokenColor(tokens.accent, scheme);
    final style = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: tokenColor(tokens.panelFg, scheme), fontSize: 13);
    final target = touchTarget(defaultTargetPlatform);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _creditsMaxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokenColor(tokens.panelBg, scheme),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final credit in credits)
                if (trimWhiteSpace(creditText(credit)) case final text
                    when text.isNotEmpty)
                  _CreditRow(
                    text: text,
                    link: creditLink(credit),
                    style: style,
                    accent: accent,
                    target: target,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One credit of the sheet: its [text], a link opening [link] in the app the device opens a link
/// in where it names one, the touch [target] high.
final class _CreditRow extends StatelessWidget {
  const _CreditRow({
    required this.text,
    required this.link,
    required this.style,
    required this.accent,
    required this.target,
  });

  /// The text the credit's markup shows.
  final String text;

  /// The web address the credit links to, or `null` where it names none.
  final String? link;

  /// The style the credit is written in.
  final TextStyle style;

  /// The colour a link is drawn in.
  final Color accent;

  /// The least height of the row, the platform's touch target.
  final double target;

  @override
  Widget build(BuildContext context) {
    final link = this.link;
    final line = ConstrainedBox(
      constraints: BoxConstraints(minHeight: target),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Text(
          text,
          style: link == null
              ? style
              : style.copyWith(
                  color: accent,
                  decoration: TextDecoration.underline,
                  decorationColor: accent,
                ),
        ),
      ),
    );
    if (link == null) return line;
    return Semantics(
      link: true,
      child: TapTarget(
        onTap: () => unawaited(DeviceLinkOpener().open(link)),
        borderRadius: BorderRadius.circular(4),
        child: line,
      ),
    );
  }
}
