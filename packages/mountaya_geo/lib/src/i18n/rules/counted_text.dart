import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../format/rules/format_number.dart';
import 'filled_text.dart';

/// The counted word [word] written for [count] in [language]
/// (`geo.i18n.counted-words`): the form its language names for
/// the count, with the count in place of its `{count}` placeholder.
///
/// A counted word is what the elements' words table writes for a word that
/// counts, a map of the forms CLDR's plural rules name, `{'one': '{count}
/// result', 'other': '{count} results'}`. The form is the language's: in
/// French the `one` form for zero and one, and in English, as in every language
/// the table does not hold, the `one` form for one; any other count, and a
/// count whose form the word does not state, takes the `other` form.
///
/// The count is written by the locale services in [language] (`formatNumber`),
/// its digits and its grouping that language's, never digits assembled by
/// hand: 1234 is `1,234` in English and `1 234` in French, grouped by a narrow
/// no-break space, U+202F. The first `{count}` a form holds takes it, and a
/// form that holds none is written as it is.
///
/// `null` where [word] is no counted word, a map holding no `other` form that
/// is text: no rule of the geo layer throws, so the refusal is an answer.
String? countedText(Object? word, int count, rest_schema.Language language) {
  if (word is! Map<String, Object?>) return null;
  final other = word['other'];
  if (other is! String) return null;
  final isOne = language == rest_schema.Language.fr
      ? count == 0 || count == 1
      : count == 1;
  final one = word['one'];
  final form = isOne && one is String ? one : other;
  final placeholder = firstPlaceholder(form, name: 'count');
  if (placeholder == null) return form;
  return form.replaceRange(
    placeholder.$1,
    placeholder.$2,
    formatNumber(count.toDouble(), language, maximumFractionDigits: 0),
  );
}
