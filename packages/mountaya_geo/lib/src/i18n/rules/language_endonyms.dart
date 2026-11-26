import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../generated/language_endonyms.dart' as generated;

/// Each label language's name in its own tongue, keyed by REST's `Language`,
/// the same whatever language the reader reads: a French reader picking German
/// reads `Deutsch`.
///
/// It is the table the contract's words table holds, printed from it, aliased
/// here so a consumer names it from the i18n topic.
const Map<rest_schema.Language, String> languageEndonyms =
    generated.languageEndonyms;
