/// How an edit reads a position on the screen: the map's projection from a
/// position, `[longitude, latitude]`, to the point it is drawn at, `[x, y]`
/// in the screen's logical pixels, and back.
///
/// An edit measures in pixels because its magnet reads alike at every zoom:
/// zoomed in, the same pixels span less ground, so the magnet narrows exactly
/// where the editor is being precise. A logical pixel is the point iOS draws
/// in and the density-independent pixel of Android, so a magnet reaches as
/// far under the finger on every screen.
///
/// The renderer's own projection is one, read as the map is drawn; a consumer
/// drawing a map of their own hands their renderer's, and a test any pair of
/// functions.
final class ScreenProjection {
  /// A projection through [point] and back through [position].
  const ScreenProjection({required this.point, required this.position});

  /// Where a position is drawn on the screen, `[x, y]` in logical pixels.
  final List<double> Function(List<double> position) point;

  /// The position drawn at a point of the screen, `[longitude, latitude]`.
  final List<double> Function(List<double> point) position;

  @override
  String toString() => 'ScreenProjection';
}
