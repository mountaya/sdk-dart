import 'package:meta/meta.dart';

import 'layers.dart';

/// What a layers selection holds (`geo.layers.selection`,
/// `geo.layers.selection-instant`): the layers catalogue the map it drives
/// answered, the terrain, the classic overlay and the enrichments asked for,
/// the instant pinned, and the refusal of the latest command or catalogue read
/// to settle, where it failed.
///
/// The selection is what was asked for and the map is what is drawn: a
/// command the map refuses keeps what it asked for, and reports the refusal
/// until a later command settles (`geo.layers.selection-outcome`), so the two
/// disagree openly rather than a picker snapping back with no word said.
///
/// Two are equal where they hold the same catalogue and choices, the same
/// moment pinned whatever zone each instant is written in, and the same
/// refusal, the very object, so two refusals are two states.
@immutable
final class LayersSelection {
  /// A selection holding the catalogue, the choices and the instant given,
  /// the [enrichments] held as given; the empty selection where none is
  /// given.
  LayersSelection({
    this.catalogue,
    this.terrain,
    this.overlay,
    List<String> enrichments = const [],
    this.instant,
    this.refusal,
  }) : enrichments = List.unmodifiable(enrichments);

  /// The layers catalogue the map answered, or `null` before it lands.
  final Layers? catalogue;

  /// The slug of the terrain selected, or, once the catalogue lands with none
  /// selected, of the terrain the map reports it shows, `null` where it
  /// reports none.
  final String? terrain;

  /// The slug of the classic overlay selected, or `null` for none.
  final String? overlay;

  /// The slugs of the enrichments turned on, in the order they were turned
  /// on.
  final List<String> enrichments;

  /// The instant a reader pinned, which the map's time-aware overlays show,
  /// or `null` for none, which is the clock's reading (`overlayInstant`).
  final DateTime? instant;

  /// What the map failed with for the latest command or catalogue read to
  /// settle, or `null` where it succeeded, or none has settled since the
  /// selection began driving its map.
  final Object? refusal;

  @override
  bool operator ==(Object other) {
    if (other is! LayersSelection ||
        other.catalogue != catalogue ||
        other.terrain != terrain ||
        other.overlay != overlay ||
        !_sameMoment(other.instant, instant) ||
        !identical(other.refusal, refusal) ||
        other.enrichments.length != enrichments.length) {
      return false;
    }
    for (var index = 0; index < enrichments.length; index++) {
      if (other.enrichments[index] != enrichments[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    catalogue,
    terrain,
    overlay,
    Object.hashAll(enrichments),
    instant?.microsecondsSinceEpoch,
    identityHashCode(refusal),
  );

  @override
  String toString() =>
      'LayersSelection(terrain: $terrain, overlay: $overlay, '
      'enrichments: $enrichments, instant: ${instant?.toUtc()}, '
      'refusal: $refusal, '
      'catalogue: ${catalogue == null ? 'none' : 'held'})';
}

/// Whether [a] and [b] are one moment, or both none, whatever zone each is
/// written in, where `DateTime.==` tells a UTC instant from a local one.
bool _sameMoment(DateTime? a, DateTime? b) =>
    a == null ? b == null : b != null && a.isAtSameMomentAs(b);
