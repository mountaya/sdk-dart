import 'package:meta/meta.dart';

/// What one attempt of a Data API operation sends of its document: the digest alone, the
/// document alone, or both.
@immutable
final class PersistedQueryAttempt {
  /// An attempt sending [digest], where it is not `null`, and the document, where [sendsDocument].
  const PersistedQueryAttempt({
    required this.digest,
    required this.sendsDocument,
  });

  /// The persisted-query digest the attempt sends, or `null` where it sends none.
  final String? digest;

  /// Whether the attempt sends the document itself.
  final bool sendsDocument;

  /// Whether the attempt sends a digest and leaves the document out, which is the one attempt a
  /// server answers by asking for the document.
  bool get isDigestOnly => digest != null && !sendsDocument;

  @override
  bool operator ==(Object other) =>
      other is PersistedQueryAttempt &&
      other.digest == digest &&
      other.sendsDocument == sendsDocument;

  @override
  int get hashCode => Object.hash(digest, sendsDocument);

  @override
  String toString() =>
      'PersistedQueryAttempt(digest: $digest, sendsDocument: $sendsDocument)';
}
