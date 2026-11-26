import 'language_tag.dart';

/// The primary language subtag of [locale] in lower case: `fr` for `fr-CA`
/// and `FR_ca`, and `en` for a value that is no language tag.
String primaryLanguage(String locale) =>
    languageTag(locale).split('-').first.toLowerCase();
