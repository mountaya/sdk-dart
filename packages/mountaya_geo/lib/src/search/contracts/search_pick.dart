import 'package:meta/meta.dart';

import 'search_highlight.dart';
import 'search_pick_camera.dart';

/// What picking a search result does to a map (`geo.search.pick`): how the
/// camera moves, `null` where it stays, and what the map's search highlight is
/// handed, `null` where nothing is marked, which takes down the mark of the
/// pick before.
///
/// Two are equal where both members are.
@immutable
final class SearchPick {
  /// A pick moving the camera by [camera] and marking [mark].
  const SearchPick({this.camera, this.mark});

  /// How the camera moves onto the result, or `null` where it stays.
  final SearchPickCamera? camera;

  /// What the map's search highlight draws, or `null` where nothing is marked.
  final SearchHighlight? mark;

  @override
  bool operator ==(Object other) =>
      other is SearchPick && other.camera == camera && other.mark == mark;

  @override
  int get hashCode => Object.hash(camera, mark);

  @override
  String toString() => 'SearchPick(camera: $camera, mark: $mark)';
}
