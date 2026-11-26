import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/rules/label_language.dart';

/// The display name of a catalogue entry (an activity, a category, an
/// overlay, a terrain) whose names per language are [names] and whose
/// identifier is [slug], for a reader of [language]: its name in that
/// language, else its English name, else its slug (`geo.i18n.localized-name`).
///
/// [names] holds each language's `name`, keyed by REST's `Language`,
/// `Language.fr`, as the contract's `Locales` holds one per language. The
/// language is read as a label language is, by its primary subtag
/// (`labelLanguage`), so `fr-CA` and `FR` read French and a language the
/// catalogue is not keyed by reads English. A name that is the empty string
/// falls through as a missing one does, since the wire's name may carry one; a
/// name of white space is a name. The slug is the last answer, so a picker in a
/// language nobody translated the catalogue into still says what each entry
/// is.
String localizedName(
  Map<rest_schema.Language, String?> names,
  String slug,
  String? language,
) {
  for (final name in [
    names[labelLanguage(language)],
    names[rest_schema.Language.en],
  ]) {
    if (name != null && name.isNotEmpty) return name;
  }
  return slug;
}
