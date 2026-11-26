import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../style/rules/label_language.dart';

/// The language the Data API answers a search in for a reader's language
/// [tag], spelled as the API spells it: the language a map labels in for that
/// tag (`labelLanguage`), in capitals.
///
/// So the answers a search returns and the labels on the map beside it are one
/// language for every tag: `fr-CH` asks in `FR`, `de_AT` in `DE`, and a tag
/// naming none of the map's languages, or no tag, asks in `EN`. Only the ASCII
/// letters are written in capitals, the only ones a label language is spelled
/// in.
data_schema.Language dataLanguageFor(String? tag) => data_schema.Language(
  String.fromCharCodes([
    for (final unit in labelLanguage(tag).codeUnits)
      unit >= 0x61 && unit <= 0x7a ? unit - 0x20 : unit,
  ]),
);
