/// A capability this SDK does not run, and the sentence of SPEC.md section 11 that grants it.
///
/// A scope covers an entry whole and never a case of it, and it is reported `scoped` rather than
/// skipped, since a skip is indistinguishable from a runner nobody wrote (SPEC.md section 9).
final class Scope {
  /// A scope of every capability of [layer], or of the one capability [id].
  const Scope({required this.sentence, this.layer, this.id})
    : assert(
        (layer == null) != (id == null),
        'a scope is by layer or by id, never both',
      );

  /// The bold opening of the section 11 bullet that grants the scope, word for word.
  final String sentence;

  /// The layer the scope covers whole, or `null` for a scope by id.
  final String? layer;

  /// The one capability the scope covers, or `null` for a scope by layer.
  final String? id;

  /// Whether the scope covers the capability [capability] of [capabilityLayer].
  bool covers(String capability, String capabilityLayer) =>
      capability == id || capabilityLayer == layer;
}

/// The scopes SPEC.md section 11 grants: the studio by layer, since the studio is
/// TypeScript-only, and the browser refusal of the secret key by id, since this SDK publishes no
/// browser target.
///
/// Nothing else is scoped.
const List<Scope> scopes = [
  Scope(layer: 'studio', sentence: 'No studio layer.'),
  Scope(
    id: 'transport.browser.secret-key',
    sentence: 'No browser refusal for the secret key.',
  ),
];
