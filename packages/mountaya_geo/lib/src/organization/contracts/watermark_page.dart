import 'package:meta/meta.dart';

/// A browser document a map is drawn in, its serialized [origin] and whether
/// it [isTopLevel], no frame holding it (`geo.organization.watermark`).
///
/// A map this SDK draws is in no browser document, so no library publishes
/// it, and `MapView` reads `organizationWatermark`, which takes none; the
/// contract states the browser's case so the rule's page form,
/// `watermarkOnPage`, answers every case its fixture holds.
///
/// Two are equal where every member is.
@immutable
final class WatermarkPage {
  /// The document of [origin], top-level where [isTopLevel] is true.
  const WatermarkPage({required this.origin, required this.isTopLevel});

  /// The document's origin as a browser serializes it, a scheme, a host and
  /// a port where it is not the scheme's own, `https://app.mountaya.com`.
  final String origin;

  /// Whether the document is a top-level page, no frame holding it.
  final bool isTopLevel;

  @override
  bool operator ==(Object other) =>
      other is WatermarkPage &&
      other.origin == origin &&
      other.isTopLevel == isTopLevel;

  @override
  int get hashCode => Object.hash(origin, isTopLevel);

  @override
  String toString() =>
      'WatermarkPage(origin: $origin, isTopLevel: $isTopLevel)';
}
