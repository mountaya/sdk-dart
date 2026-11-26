import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show PixelPadding;

/// Where the view drawing a map laid it out, and how far inside its edges
/// its safe area stands, the part of it the device leaves visible: what the
/// view tells its engine (`MapEngine.shown`), and what a control stack laid
/// over the map reads its safe area and the watermark's frame through, as
/// `sdk-swift`'s `MapEngine.shown(at:)` and `safeAreaShown(_:)` record them.
///
/// Every number is in the window's logical pixels. Two are equal where every
/// number is.
@immutable
final class ShownMap {
  /// A map laid out [width] by [height] with its top-left corner at [left]
  /// and [top] in the window, its safe area [safeArea] inside its edges.
  const ShownMap({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.safeArea,
  });

  /// How far the map's left edge stands from the window's.
  final double left;

  /// How far the map's top edge stands from the window's.
  final double top;

  /// The map's width.
  final double width;

  /// The map's height.
  final double height;

  /// How far inside each of the map's edges its safe area stands.
  final PixelPadding safeArea;

  @override
  bool operator ==(Object other) =>
      other is ShownMap &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height &&
      other.safeArea == safeArea;

  @override
  int get hashCode => Object.hash(left, top, width, height, safeArea);
}
