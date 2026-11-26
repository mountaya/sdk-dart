import 'package:meta/meta.dart';

/// What a map hears that a refusal of access stands or ends on
/// (`map.events.access-standing`): a request refused, a tile of a source
/// loading, or a style loading.
@immutable
final class AccessAnswer {
  const AccessAnswer._(this._kind, this.source);

  /// A request refused access, from [source], or from none: a style, a
  /// sprite, a glyph or the layers catalogue.
  const AccessAnswer.refused(String? source) : this._(0, source);

  /// A tile of [source] loading.
  const AccessAnswer.tile(String source) : this._(1, source);

  /// A style loading.
  static const AccessAnswer style = AccessAnswer._(2, null);

  final int _kind;

  /// The source refused or loading, or `null` for a refusal naming none and
  /// for a style.
  final String? source;

  /// Whether the answer is a refusal.
  bool get isRefusal => _kind == 0;

  /// Whether the answer is a tile loading.
  bool get isTile => _kind == 1;

  /// Whether the answer is a style loading.
  bool get isStyle => _kind == 2;

  @override
  bool operator ==(Object other) =>
      other is AccessAnswer && other._kind == _kind && other.source == source;

  @override
  int get hashCode => Object.hash(_kind, source);

  @override
  String toString() => switch (_kind) {
    0 => 'AccessAnswer.refused($source)',
    1 => 'AccessAnswer.tile($source)',
    _ => 'AccessAnswer.style',
  };
}
