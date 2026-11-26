import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show LayerRank;

/// One of the three geometries a map draws from data over what it holds: the
/// [preview] of an itinerary being planned, the [highlight] of what a reader
/// picked, and the [emphasis] of the leg a reader points at
/// (`map.geometry.slots`).
///
/// Each holds one geometry in a colour, apart from the others, so writing one
/// never clears another. Each draws from a source of its own as the
/// itinerary's cased line, the highlight alone adding a circle for a point
/// (`map.geometry.layers`).
enum GeometrySlot {
  /// An itinerary being planned, drawn just above the itinerary lines.
  preview('preview', '#2b8a3e'),

  /// What a reader picked, a result from a list, drawn above every content
  /// band.
  highlight('highlight', '#f59f00'),

  /// The leg a reader points at, drawn just above the itinerary lines.
  emphasis('emphasis', '#e9501e');

  const GeometrySlot(this.id, this.color);

  /// The slot's name, as the contract spells it.
  final String id;

  /// The colour the slot draws in where a call names none.
  @internal
  final String color;

  /// The band the slot draws at: the highlight at the chrome band, as what
  /// the reader is doing, and the preview and the emphasis at the band just
  /// above the itinerary lines they accompany.
  @internal
  int get rank => switch (this) {
    GeometrySlot.highlight => LayerRank.chrome.rank,
    GeometrySlot.preview ||
    GeometrySlot.emphasis => LayerRank.itineraryFocus.rank,
  };

  /// The id of the source the slot draws from, `mountaya-` then its name.
  @internal
  String get sourceId => 'mountaya-$id';
}
