import 'speech_outcome.dart';

/// A sentence the platform's speech settled, and what became of it.
final class SettledSentence {
  /// Creates the report of [text], in [language], settled as [outcome].
  const SettledSentence({
    required this.text,
    required this.language,
    required this.outcome,
  });

  /// The sentence.
  final String text;

  /// The BCP 47 tag of the voice it was to be said in, or null for the platform's own voice.
  final String? language;

  /// What became of it.
  final SpeechOutcome outcome;

  @override
  bool operator ==(Object other) =>
      other is SettledSentence &&
      other.text == text &&
      other.language == language &&
      other.outcome == outcome;

  @override
  int get hashCode => Object.hash(text, language, outcome);

  @override
  String toString() =>
      'SettledSentence(text: $text, language: $language, '
      'outcome: ${outcome.name})';
}
