import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show isWatermarkKeptClear;

import '../../map/contracts/shown_map.dart';
import '../../map/engines/map_engine.dart';
import '../contracts/map_space.dart';
import '../rules/watermark_frame.dart';
import 'map_state_builder.dart';
import 'safe_area_builder.dart';

/// A box laid over a map, as `MapControls` is, that builds what it holds with
/// the map's space in it (`MapSpace`), each rect in the box's own logical
/// pixels.
///
/// With a map a view draws, the space is the map's own: the rect the view laid
/// it out at and its safe area, which the view tells its engine
/// (`MapEngine.shown`), read into the box through where the box stands in the
/// window, and the watermark's frame measured from the top-left corner of
/// that safe area, as `sdk-swift`'s `MapControls` reads them. A box laid over
/// more than the map, a header above it among it, so keeps to the map and
/// clear of the mark where the map draws it, never where the box's own corner
/// stands. A box given no map, or one whose map no view draws yet, takes its
/// own space: its safe area, the window's as `SafeAreaBuilder` reads it, and
/// the frame measured from that safe area's top-left corner. Both places are
/// read again after every frame that moves either, the map's by its view and
/// the box's by its own measure.
///
/// The frame is held while the map's read of its organization keeps it clear
/// (Geo's `isWatermarkKeptClear`), from the first draw while the read waits,
/// and always where no map is given, as a waiting read holds it.
final class MapSpaceBuilder extends StatefulWidget {
  /// A box building [builder] with the space of [map] in it.
  const MapSpaceBuilder({super.key, required this.map, required this.builder});

  /// The map the box is laid over, or `null` for none.
  final MapEngine? map;

  /// Called to build what the box holds, with the map's space in it.
  final Widget Function(BuildContext context, MapSpace space) builder;

  @override
  State<MapSpaceBuilder> createState() => _MapSpaceBuilderState();
}

final class _MapSpaceBuilderState extends State<MapSpaceBuilder> {
  StreamSubscription<ShownMap?>? _shownChanges;

  /// Where the view drawing the map laid it out last, or `null` while none
  /// draws it or no map is given.
  ShownMap? _shown;

  /// Where the box's top-left corner stood in the window at its last measure,
  /// or `null` before the first.
  Offset? _origin;

  @override
  void initState() {
    super.initState();
    _follow(widget.map);
  }

  @override
  void didUpdateWidget(MapSpaceBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.map, widget.map)) {
      _release();
      _follow(widget.map);
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _follow(MapEngine? map) {
    _shown = map?.shownMap;
    _shownChanges = map?.shownMapChanges.listen((shown) {
      if (!mounted || shown == _shown) return;
      setState(() => _shown = shown);
    });
  }

  void _release() {
    final changes = _shownChanges;
    _shownChanges = null;
    if (changes != null) unawaited(changes.cancel());
  }

  /// Keeps where the box stands in the window, building again only where the
  /// map's space is read through it.
  void _measured(Rect box, Rect safeArea) {
    final origin = box.topLeft;
    if (origin == _origin) return;
    if (_shown == null) {
      _origin = origin;
      return;
    }
    setState(() => _origin = origin);
  }

  @override
  Widget build(BuildContext context) => MapStateBuilder<bool>(
    map: widget.map,
    select: (state) => isWatermarkKeptClear(
      state.organizationRead,
      whiteLabel: state.organization?.white_label ?? false,
    ),
    builder: (context, isKeptClear) => SafeAreaBuilder(
      onMeasured: _measured,
      builder: (context, safeArea) => widget.builder(
        context,
        _spaceOf(safeArea, isKeptClear: isKeptClear ?? true),
      ),
    ),
  );

  /// The space the box holds, its own [safeArea] where no view draws the map,
  /// the frame held where [isKeptClear].
  MapSpace _spaceOf(Rect safeArea, {required bool isKeptClear}) {
    final shown = _shown;
    final origin = _origin;
    if (shown == null || origin == null) {
      return MapSpace(
        safeArea: safeArea,
        keepClear: isKeptClear ? watermarkFrame(safeArea.topLeft) : null,
      );
    }
    final map = Rect.fromLTWH(
      shown.left - origin.dx,
      shown.top - origin.dy,
      shown.width,
      shown.height,
    );
    final inset = shown.safeArea;
    final mapSafeArea = Rect.fromLTRB(
      map.left + inset.left,
      map.top + inset.top,
      map.right - inset.right,
      map.bottom - inset.bottom,
    );
    // The box keeps to the part of the map's safe area it covers, and to its
    // own where it covers none of it.
    final covered = mapSafeArea.intersect(safeArea);
    return MapSpace(
      map: map,
      safeArea: covered.width < 0 || covered.height < 0 ? safeArea : covered,
      keepClear: isKeptClear ? watermarkFrame(mapSafeArea.topLeft) : null,
    );
  }
}
