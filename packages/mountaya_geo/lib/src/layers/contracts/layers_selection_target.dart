import 'layers.dart';

/// The map a layers selection drives (`geo.layers.selection`,
/// `geo.layers.selection-instant`): the layers catalogue it reads, the
/// terrain, classic overlay and enrichments it draws, the instant its
/// time-aware overlays show, and the terrain it reports it shows.
///
/// `MapEngine` is one; a map of an app's own, or a test's double, is another.
/// Each command completes once the map drew what it asked for, and completes
/// with an error where the map refused it, which the selection reports; a
/// command that throws before it returns a future is refused all the same. It
/// is compared by identity, so a selection handed the map it drives already
/// changes nothing.
abstract interface class LayersSelectionTarget {
  /// The slug of the catalogue terrain the map shows, or `null` where it shows
  /// none: before one is up, or under a style of the app's own.
  String? get terrain;

  /// Answers the layers catalogue: every terrain and overlay the credential
  /// draws.
  Future<Layers> loadLayers();

  /// Switches the base map to the terrain [slug] names, the catalogue's first
  /// where it names none.
  Future<void> setTerrain([String? slug]);

  /// Draws the classic overlay [slug] names in place of the one drawn before.
  Future<void> setOverlay(String slug);

  /// Takes the classic overlay drawn off.
  Future<void> clearOverlay();

  /// Draws the enrichment [slug] names on top of what is drawn.
  Future<void> addEnrichment(String slug);

  /// Takes the enrichment [slug] names off.
  Future<void> removeEnrichment(String slug);

  /// Draws the map's time-aware overlays for [instant], or, where it is `null`,
  /// for none pinned: the present, as the map's own time reads it.
  ///
  /// A map that draws no such overlay stamps nothing and completes.
  Future<void> setInstant(DateTime? instant);
}
