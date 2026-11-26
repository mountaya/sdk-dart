import 'package:flutter/widgets.dart';

import '../../map/contracts/map_state.dart';
import '../../map/engines/map_engine.dart';
import '../engines/engine_listenable.dart';

/// A builder over what [select] reads of a map's state, drawing again only
/// where it changes: a control's zoom, a compass's bearing, a panel's concepts.
///
/// It follows [map]'s states while it stands, through one listenable for the
/// map it is handed, and none with no map, where [select] reads nothing and
/// [builder] is handed `null`.
final class MapStateBuilder<T> extends StatefulWidget {
  /// A builder over [map], reading its state through [select].
  const MapStateBuilder({
    super.key,
    required this.map,
    required this.select,
    required this.builder,
  });

  /// The map whose state is read, or `null` for none.
  final MapEngine? map;

  /// What of the state the builder draws.
  final T Function(MapState state) select;

  /// Called to build from what [select] read, `null` with no map.
  final Widget Function(BuildContext context, T? selected) builder;

  @override
  State<MapStateBuilder<T>> createState() => _MapStateBuilderState<T>();
}

final class _MapStateBuilderState<T> extends State<MapStateBuilder<T>> {
  EngineListenable<MapState>? _listenable;
  T? _selected;

  @override
  void initState() {
    super.initState();
    _follow(widget.map);
  }

  @override
  void didUpdateWidget(MapStateBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.map, widget.map)) {
      _release();
      _follow(widget.map);
    } else if (widget.map case final map?) {
      _selected = widget.select(map.state);
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _follow(MapEngine? map) {
    if (map == null) {
      _selected = null;
      return;
    }
    _selected = widget.select(map.state);
    _listenable = EngineListenable<MapState>(map)..addListener(_changed);
  }

  void _release() {
    final listenable = _listenable;
    _listenable = null;
    if (listenable == null) return;
    listenable
      ..removeListener(_changed)
      ..dispose();
  }

  void _changed() {
    final map = widget.map;
    if (map == null || !mounted) return;
    final next = widget.select(map.state);
    if (next == _selected) return;
    setState(() => _selected = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _selected);
}
