/// A refusal of the printer, named by where in the model it sits: a `modelVersion` it was not
/// written for, a `kind` it does not know, a name Dart cannot spell, or a synthesized name another
/// type already holds (SPEC.md section 3).
///
/// The printer never skips what it refuses.
final class PrinterError implements Exception {
  /// A refusal saying [message].
  PrinterError(this.message);

  /// What was refused, and where.
  final String message;

  @override
  String toString() => 'PrinterError: $message';
}
