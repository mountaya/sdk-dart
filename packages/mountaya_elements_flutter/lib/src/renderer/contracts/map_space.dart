import 'package:flutter/painting.dart' show Rect;
import 'package:meta/meta.dart';

/// The space a box laid over a map keeps to, each rect in the box's own
/// logical pixels from its top-left corner: where the map stands, the part
/// of the map's safe area the box covers, which what the box holds keeps to,
/// and the watermark's frame, which nothing it holds lays over.
///
/// It carries the three rects from the builder that reads them to the stack
/// that lays out by them, which compares each apart.
@immutable
final class MapSpace {
  /// The space of a map at [map], whose safe area covers [safeArea] of the
  /// box, clear of [keepClear].
  const MapSpace({this.map, required this.safeArea, this.keepClear});

  /// Where the map stands, which cuts what cannot stand whole inside it, or
  /// `null` where the box is the map's space itself: a box given no map, or
  /// one whose map no view draws yet.
  final Rect? map;

  /// The part of the box the map's safe area covers, which what the box
  /// holds keeps to.
  final Rect safeArea;

  /// The watermark's frame while the map keeps it clear, or `null` once the
  /// map's read answers that its organization holds white label.
  final Rect? keepClear;
}
