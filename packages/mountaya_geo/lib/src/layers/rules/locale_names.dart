import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// Each language's `name` among [locales], keyed by REST's `Language`, as
/// `localizedName` reads an entry's names.
Map<rest_schema.Language, String?> localeNames(tile_schema.Locales locales) => {
  rest_schema.Language.de: locales.de?['name'],
  rest_schema.Language.en: locales.en?['name'],
  rest_schema.Language.es: locales.es?['name'],
  rest_schema.Language.fr: locales.fr?['name'],
  rest_schema.Language.it: locales.it?['name'],
  rest_schema.Language.ja: locales.ja?['name'],
  rest_schema.Language.zh: locales.zh?['name'],
};
