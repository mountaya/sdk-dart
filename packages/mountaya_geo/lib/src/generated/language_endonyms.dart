// GENERATED FILE. DO NOT EDIT.
//
// Printed by `mise run generate` from `sdk/elements/words.json` of
// mountaya/schemas, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// A value that is wrong here is a defect in the contract's table, fixed
// there and printed again, and the next print overwrites any edit
// (SPEC.md section 3).

import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// Each label language's name in its own tongue, keyed by REST's `Language`,
/// the same whatever language the reader reads: a French reader picking German
/// reads `Deutsch`.
const Map<rest_schema.Language, String> languageEndonyms = {
  rest_schema.Language('de'): 'Deutsch',
  rest_schema.Language('en'): 'English',
  rest_schema.Language('es'): 'Español',
  rest_schema.Language('fr'): 'Français',
  rest_schema.Language('it'): 'Italiano',
  rest_schema.Language('ja'): '日本語',
  rest_schema.Language('zh'): '中文',
};
