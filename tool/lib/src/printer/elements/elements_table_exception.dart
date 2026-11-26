/// A refusal of the elements' printer: a table of `sdk/elements/` it cannot
/// print whole, with what it found and where.
///
/// The printer refuses rather than skipping, so a table the contract grows is
/// printed whole or not at all.
final class ElementsTableException implements Exception {
  /// Creates the refusal saying [message].
  const ElementsTableException(this.message);

  /// What the printer found, and where in `sdk/elements/`.
  final String message;

  @override
  String toString() => 'ElementsTableException: $message';
}
