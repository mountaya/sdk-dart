import '../../camera/contracts/zoom_bounds.dart';
import '../contracts/tile_source.dart';

/// The zoom window a tile specification paints across, its layers' and never
/// its sources' (`geo.layers.paint-zoom-range`): from the lowest `zoom_min`
/// to the highest `zoom_max` of every layer of every one of [sources].
///
/// A source's own zoom range says where its tiles are served, and a layer
/// drawing from it keeps painting past that on overzoomed tiles, so it bounds
/// nothing here. `null` where no source holds a layer: nothing paints at any
/// zoom.
ZoomBounds? paintZoomRange(List<TileSource> sources) {
  int? lowest;
  int? highest;
  for (final source in sources) {
    for (final layer in source.layers) {
      if (lowest == null || layer.zoom_min < lowest) lowest = layer.zoom_min;
      if (highest == null || layer.zoom_max > highest) highest = layer.zoom_max;
    }
  }
  if (lowest == null || highest == null) return null;
  return ZoomBounds(minZoom: lowest.toDouble(), maxZoom: highest.toDouble());
}
