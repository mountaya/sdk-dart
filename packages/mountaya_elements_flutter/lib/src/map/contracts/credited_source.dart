import 'package:meta/meta.dart';

/// A source of a map's style as its credit is read
/// (`map.style.attribution`): the credit it states, which may be absent or
/// blank, and whether a layer draws it at the camera's zoom.
@immutable
final class CreditedSource {
  /// A source stating [attribution], drawn where [isDrawn].
  const CreditedSource(this.attribution, {required this.isDrawn});

  /// The credit the source states, or `null` where it states none.
  final String? attribution;

  /// Whether a layer of the style draws the source at the camera's zoom.
  final bool isDrawn;

  @override
  bool operator ==(Object other) =>
      other is CreditedSource &&
      other.attribution == attribution &&
      other.isDrawn == isDrawn;

  @override
  int get hashCode => Object.hash(attribution, isDrawn);

  @override
  String toString() => 'CreditedSource($attribution, isDrawn: $isDrawn)';
}
