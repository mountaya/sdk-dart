import 'package:meta/meta.dart';

/// A source of the base map a `ScriptedMapSurface` draws, as its credit is
/// read (`map.style.attribution`): the credit it states, its style's own or,
/// where the style states none, the one its TileJSON answers, which may be
/// absent or blank, and whether a layer of the base map draws it at the
/// camera's zoom.
@immutable
final class ScriptedSource {
  /// A base map's source crediting [attribution], drawn where [isDrawn].
  const ScriptedSource({required this.attribution, required this.isDrawn});

  /// The credit the source states, or `null` where it states none.
  final String? attribution;

  /// Whether a layer of the base map draws the source at the camera's zoom.
  final bool isDrawn;

  @override
  bool operator ==(Object other) =>
      other is ScriptedSource &&
      other.attribution == attribution &&
      other.isDrawn == isDrawn;

  @override
  int get hashCode => Object.hash(attribution, isDrawn);

  @override
  String toString() =>
      'ScriptedSource(attribution: $attribution, isDrawn: $isDrawn)';
}
