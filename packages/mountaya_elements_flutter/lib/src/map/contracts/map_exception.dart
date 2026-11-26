import '../../seams/contracts/geolocation_refusal.dart';
import 'map_exception_kind.dart';

/// A command a map engine refuses, the map left as it was.
///
/// Its [kind] is the contract's word for the refusal, declared as data, so a
/// caller and a conformance runner read [MapExceptionKind.id] and never the
/// message, which is written for a developer reading a log.
final class MapException implements Exception {
  /// A refusal of [kind], naming [name], with the [reason] a geolocation gave
  /// for a fix it refused.
  const MapException(this.kind, {required this.name, this.reason});

  /// Which refusal it is.
  final MapExceptionKind kind;

  /// What the command named: the layer's, the marker's or the result's id,
  /// the terrain's or the overlay's slug, the member of a camera move or a fit
  /// refused, the window or the lock as written, or the call a closed map
  /// refused.
  final String name;

  /// The reason the device's geolocation named for answering no fix, for a
  /// refusal of kind [MapExceptionKind.fixRefused], and `null` for every other.
  final GeolocationRefusal? reason;

  /// What happened and what to do, for a developer reading a log.
  String get message => _message(kind, name, reason);

  @override
  bool operator ==(Object other) =>
      other is MapException &&
      other.kind == kind &&
      other.name == name &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(kind, name, reason);

  @override
  String toString() => 'MapException(${kind.id}): $message';
}

String _message(
  MapExceptionKind kind,
  String name,
  GeolocationRefusal? reason,
) => switch (kind) {
  MapExceptionKind.layerNotFound =>
    'MapEngine: no layer is drawn under "$name". It was never added, or it '
        'was removed.',
  MapExceptionKind.terrainNotFound =>
    'MapEngine: the Tile API\'s catalogue lists no terrain "$name"; pass a '
        'slug its getTileLayers lists, or none for its first.',
  MapExceptionKind.markerNotFound =>
    'MapEngine: no marker is shown under "$name". It was never added, or it '
        'was removed.',
  MapExceptionKind.overlayNotFound =>
    'MapEngine: the Tile API\'s catalogue lists no overlay "$name"; pass a '
        'slug its getTileLayers lists.',
  MapExceptionKind.analysisNotFound =>
    'MapEngine: no result is drawn under "$name". It was never added, or it '
        'was removed.',
  MapExceptionKind.positionRefused =>
    'MapEngine: "$name" names no place a map draws; pass [longitude, '
        'latitude] as two finite numbers, the latitude from -90 to 90.',
  MapExceptionKind.numberRefused =>
    'MapEngine: $name is no number a camera takes; pass a finite number, from '
        '0 up for a padding or a duration, or leave it out.',
  MapExceptionKind.zoomBoundsRefused =>
    'MapEngine: the zoom window $name is no window a camera takes; pass a '
        "floor from the renderer's floor up, at or under the ceiling, or "
        "release a limit to the renderer's own.",
  MapExceptionKind.maxBoundsRefused =>
    'MapEngine: the pan lock $name encloses no area; give it two finite '
        'longitudes that differ and two finite latitudes that differ, or null '
        'to lift the lock.',
  MapExceptionKind.fixRefused =>
    'MapEngine: the device answered no fix to locate '
        '(${reason?.id ?? 'no reason'}); nothing moved. A fix the app holds no '
        "permission for is denied: ask the reader in the app's own flow.",
  MapExceptionKind.closed =>
    'MapEngine: $name was asked of a closed map, which asks nothing more.',
  MapExceptionKind.typeRefused =>
    'MapEngine: a specification holds a source of type "$name", which this '
        'build does not draw; nothing of the specification was drawn.',
  MapExceptionKind.kindMismatch =>
    'MapEngine: "$name" names something of the other kind: an enrichment is '
        'added with addEnrichment and a classic overlay drawn with setOverlay, '
        'and a result is edited through the edit of its own kind.',
  MapExceptionKind.noInput =>
    'MapEngine: "$name" was drawn from an answer handed over, which holds no '
        'input to ask again with; edit its draw options alone, or add it again '
        'from an input.',
  MapExceptionKind.cancelled =>
    'MapEngine: the query for "$name" was cancelled by a later run, a '
        'removal or a clear of its kind.',
  _ => 'MapEngine: a command naming "$name" was refused (${kind.id}).',
};
