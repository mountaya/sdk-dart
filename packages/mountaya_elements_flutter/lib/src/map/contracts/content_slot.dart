import 'package:meta/meta.dart';

import 'geometry_slot.dart';

/// One place a map holds content in, which draws one request at a time: the
/// itinerary and the collection asked for by id, the itineraries and zones
/// switched on, the classic overlay, an enrichment by its slug, a
/// specification an app draws under a name of its own, a Data API result by
/// its id, a geometry slot, and the result a reader picked from a search.
///
/// Each kind of content is a slot of its own, so drawing one never clears
/// another, and a slot asked for again draws in its place
/// (`map.slots.latest-request`, `map.layers.keys`). Two slots are one where
/// they are of one kind and name the same.
@immutable
final class ContentSlot {
  const ContentSlot._(this.kind, [this.name = '']);

  /// The enrichment of [slug], of which a map draws any number, stacked.
  const ContentSlot.enrichment(String slug) : this._('enrichment', slug);

  /// A specification an app drew under [name], a name of its own.
  const ContentSlot.specification(String name) : this._('specification', name);

  /// A Data API result drawn under its [id] (`map.analysis.slots`).
  const ContentSlot.analysis(String id) : this._('analysis', id);

  /// One of the preview, the highlight and the emphasis.
  ContentSlot.geometry(GeometrySlot slot) : this._('geometry', slot.id);

  /// The itinerary drawn by id.
  static const ContentSlot itinerary = ContentSlot._('itinerary');

  /// The collection drawn by id.
  static const ContentSlot collection = ContentSlot._('collection');

  /// The itineraries of the credential's scope, switched on.
  static const ContentSlot itineraries = ContentSlot._('itineraries');

  /// The zones of the credential's scope, switched on.
  static const ContentSlot zones = ContentSlot._('zones');

  /// The classic overlay, of which a map draws one at a time.
  static const ContentSlot overlay = ContentSlot._('overlay');

  /// The result a reader picked from a search.
  static const ContentSlot searchHighlight = ContentSlot._('search-highlight');

  /// The kind of content the slot holds.
  final String kind;

  /// What the slot names within its kind: a slug, a name or an id, empty for
  /// a slot of which a map holds one.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ContentSlot && other.kind == kind && other.name == name;

  @override
  int get hashCode => Object.hash(kind, name);

  @override
  String toString() =>
      name.isEmpty ? 'ContentSlot.$kind' : 'ContentSlot.$kind($name)';
}
