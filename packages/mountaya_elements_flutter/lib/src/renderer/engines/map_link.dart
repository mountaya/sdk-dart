import 'package:flutter/widgets.dart';

import '../../map/contracts/cursor_marker_pin.dart';
import '../../map/contracts/cursor_marker_point.dart';
import '../../map/contracts/cursor_marker_target.dart';
import '../../map/contracts/leg_emphasis_target.dart';
import '../../map/contracts/map_exception.dart';
import '../../map/rules/hide_cursor_marker.dart';
import '../../map/rules/show_cursor_marker.dart';
import '../../map/rules/write_leg_emphasis.dart';
import '../contracts/map_target.dart';

/// What a data element points at, and what it has written to the map beside it and the writes it
/// owes: one cursor marker under the element's own id, [markerId], moved as the reader moves, and
/// the leg pointed at lit on the map's emphasis slot.
///
/// A profile points at a sample by its index, a table at a row by its key.
///
/// [point] says whether pointing moves what the element points at, as both native SDKs' links do:
/// a disabled element points at nothing new and only lets go, and pointing where it already points
/// moves nothing, so a pointer resting on a sample tells its handler, or writes the map, once.
///
/// It holds what the element pinned and whether it lit the slot, so it never takes down a marker
/// or a stretch another element wrote. A stretch already lit is not sent again, and a marker is
/// moved by its position alone, so a scrub never sends the itinerary's geometry. [schedule] folds
/// the targets of one frame into one write at its start, so a pointer moving faster than the
/// screen draws moves the marker at most once a frame. The element that made it calls [release]
/// as it goes.
final class MapLink {
  /// A link pinning its marker under [markerId].
  MapLink(this.markerId);

  /// The id the element's marker is pinned under.
  final String markerId;

  Object? _pointed;
  CursorMarkerPin? _pinned;
  bool _isLit = false;
  String? _litKey;
  ({MapTarget target, _Writing writing})? _owed;
  int? _frame;

  /// What the element points at, a sample's index or a row's key, `null` for nothing.
  Object? get pointed => _pointed;

  /// Points the element at what [key] names, `null` for nothing, answering whether that moved what
  /// it points at: an element not [isEnabled] points at nothing new and only lets go, and pointing
  /// where it already points moves nothing.
  bool point(Object? key, {bool isEnabled = true}) {
    if (!isEnabled && key != null) return false;
    if (_pointed == key) return false;
    _pointed = key;
    return true;
  }

  /// Whether a marker the element added stands on the map.
  bool get isPinned => _pinned != null;

  /// Whether the element lit the map's emphasis slot.
  bool get isLit => _isLit;

  /// Writes [target] to [map] at the start of the next frame, in place of any target this frame
  /// already asked for.
  void schedule(
    MapTarget target,
    CursorMarkerTarget map,
    LegEmphasisTarget emphasis, {
    String? markerColor,
    String? emphasisColor,
  }) {
    _owed = (
      target: target,
      writing: (
        map: map,
        emphasis: emphasis,
        markerColor: markerColor,
        emphasisColor: emphasisColor,
      ),
    );
    _frame ??= WidgetsBinding.instance.scheduleFrameCallback((_) {
      _frame = null;
      final owed = _owed;
      _owed = null;
      if (owed == null) return;
      final (:map, :emphasis, :markerColor, :emphasisColor) = owed.writing;
      write(
        owed.target,
        map,
        emphasis,
        markerColor: markerColor,
        emphasisColor: emphasisColor,
      );
    });
  }

  /// Writes [target] to [map] at once: the marker at its position in [markerColor], taken down
  /// where it states none, and its stretch lit on [emphasis] in [emphasisColor], what the element
  /// lit taken down where it states none.
  ///
  /// A position the map refuses leaves the marker as it stood.
  void write(
    MapTarget target,
    CursorMarkerTarget map,
    LegEmphasisTarget emphasis, {
    String? markerColor,
    String? emphasisColor,
  }) {
    _cancel();
    if (target.lngLat case final lngLat?) {
      try {
        _pinned = showCursorMarker(
          map,
          _pinned,
          CursorMarkerPoint(id: markerId, lngLat: lngLat, color: markerColor),
        );
      } on MapException {
        // The marker the map holds, if any, stands as it was.
      }
    } else {
      hideCursorMarker(map, _pinned, markerId);
      _pinned = null;
    }
    final stretch = target.stretch;
    if (stretch != null && _isLit && target.stretchKey == _litKey) return;
    _isLit = writeLegEmphasis(
      emphasis,
      isLit: _isLit,
      stretch: stretch,
      color: emphasisColor,
    );
    _litKey = _isLit ? target.stretchKey : null;
  }

  /// Takes down what the element wrote to [map], at once, drops any write still owed, and points
  /// at nothing.
  void release(CursorMarkerTarget? map, LegEmphasisTarget? emphasis) {
    _cancel();
    _pointed = null;
    if (map != null && emphasis != null) {
      write(const MapTarget(), map, emphasis);
    }
    _pinned = null;
    _isLit = false;
    _litKey = null;
  }

  void _cancel() {
    _owed = null;
    if (_frame case final frame?) {
      WidgetsBinding.instance.cancelFrameCallbackWithId(frame);
      _frame = null;
    }
  }
}

/// Where and how an owed target is written.
typedef _Writing = ({
  CursorMarkerTarget map,
  LegEmphasisTarget emphasis,
  String? markerColor,
  String? emphasisColor,
});
