import 'package:mountaya_geo/mountaya_geo.dart' show ZoomBounds;

import '../contracts/map_exception.dart';
import '../contracts/map_exception_kind.dart';
import '../contracts/zoom_limit.dart';

/// Answers the zoom window a map holds once a call states [min] and [max]
/// over the window [held] (`map.camera.zoom-window`), on a renderer whose own
/// limits are [renderer]: its floor, under which no window reaches, and the
/// ceiling it builds a map with.
///
/// A limit kept stays where [held] has it; a limit released goes back to the
/// renderer's own, the floor to its floor and the ceiling to its ceiling; a
/// limit moved takes its zoom. A window that is the one held answers it,
/// which is no move, and so nothing to tell.
///
/// It throws, with nothing applied, a [MapException] of kind
/// [MapExceptionKind.numberRefused] where a limit stated is not a finite number,
/// and of kind [MapExceptionKind.zoomBoundsRefused] where the floor stated lies under
/// the renderer's floor, where the floor lies above the ceiling stated beside
/// it, where a floor stated alone lies above the ceiling held, or where a
/// ceiling stated alone lies under the floor held: the floor read first, then
/// the ceiling, then the two together.
ZoomBounds zoomWindowAfter(
  ZoomBounds held,
  ZoomLimit min,
  ZoomLimit max,
  ZoomBounds renderer,
) {
  final floor = _stated(min, renderer.minZoom);
  final ceiling = _stated(max, renderer.maxZoom);
  final written = '${floor ?? 'kept'}...${ceiling ?? 'kept'}';
  if (floor != null) {
    if (!floor.isFinite) {
      throw MapException(MapExceptionKind.numberRefused, name: written);
    }
    if (floor < renderer.minZoom) {
      throw MapException(MapExceptionKind.zoomBoundsRefused, name: written);
    }
  }
  if (ceiling != null && !ceiling.isFinite) {
    throw MapException(MapExceptionKind.numberRefused, name: written);
  }
  final refused = switch ((floor, ceiling)) {
    (final low?, final high?) => low > high,
    (final low?, null) => low > held.maxZoom,
    (null, final high?) => high < held.minZoom,
    (null, null) => false,
  };
  if (refused) {
    throw MapException(MapExceptionKind.zoomBoundsRefused, name: written);
  }
  return ZoomBounds(
    minZoom: floor ?? held.minZoom,
    maxZoom: ceiling ?? held.maxZoom,
  );
}

/// The zoom [limit] states, the renderer's own, [released], where it is
/// released, or `null` where it is kept.
double? _stated(ZoomLimit limit, double released) {
  if (limit.isKept) return null;
  if (limit.isReleased) return released;
  return limit.zoom;
}
