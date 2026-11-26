import '../model/model.dart';
import '../model/printer_error.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import 'enum_printer.dart';
import 'printed_files.dart';

/// The name the code an error carries is printed under: one name for every surface, which no
/// surface's own vocabulary takes, since the Data API's is `ErrorCode` already (sdk/SPEC.md
/// section 3).
const String apiErrorCode = 'ApiErrorCode';

/// Where `ApiErrorCode` is printed, from the directory the packages sit in.
final String apiErrorCodePath = Unit.core.at(
  'lib/src/generated/api_error_code.dart',
);

/// Prints `ApiErrorCode`, the one open vocabulary of the codes an error carries (sdk/SPEC.md
/// section 3): the union of the codes the Map Studio API's `ErrorExtensionsCode`, the Tile API's
/// `ErrorExtensionsCode` and the Data API's `ErrorCode` declare, in that order, each code once,
/// and documented by the surfaces that declare it.
///
/// Each REST surface states its codes on its `Error` envelope's `extensions.code`, and the Data
/// API as its `ErrorCode` enum. It refuses a surface that states none, and a code that is no
/// string, since every error of every surface carries one.
void printErrorCodes(PrintedFiles files, Model model) {
  final surfaces = <(String, List<String>)>[
    ('the Map Studio API', _envelopeCodes(model.rest)),
    ('the Tile API', _envelopeCodes(model.tiles)),
    ('the Data API', _dataCodes(model)),
  ];
  final declaredBy = <String, List<String>>{};
  for (final (title, codes) in surfaces) {
    for (final code in codes) {
      declaredBy.putIfAbsent(code, () => []).add(title);
    }
  }
  final file = files.open(apiErrorCodePath);
  printEnum(
    file,
    name: apiErrorCode,
    doc:
        'The code an error carries under `extensions.code`, whichever surface answered it: '
        "the union of the codes the Map Studio API's `ErrorExtensionsCode`, the Tile API's "
        "`ErrorExtensionsCode` and the Data API's `ErrorCode` declare, so one `switch` reads "
        'a failure of any of them (`transport.errors.envelope`).\n\n'
        '`ApiException.code` and `ErrorEntry.code` take it, and `ApiException.hasCode` asks '
        'whether any entry of an error carries one.',
    integer: false,
    naming: MemberNaming.dataApi,
    values: [
      for (final MapEntry(key: code, value: titles) in declaredBy.entries)
        (
          name: code,
          value: code,
          doc:
              '`$code`, which ${_joined(titles)} ${titles.length == 1 ? 'declares' : 'declare'}.',
          deprecation: null,
        ),
    ],
  );
  files.emit(file);
}

/// The codes a REST surface's `Error` envelope states under `extensions.code`, in its order.
List<String> _envelopeCodes(ApiSurface surface) {
  final where = '${surface.key}.schemas.Error';
  final envelope = [
    for (final schema in surface.schemas)
      if (schema.name == 'Error' && schema.isEnvelope) schema,
  ].firstOrNull;
  if (envelope is! ObjectSchema) {
    throw PrinterError(
      '$where: no `Error` envelope object, whose `extensions.code` states the codes an error '
      'of the surface carries',
    );
  }
  final extensions = [
    for (final property in envelope.properties)
      if (property.name == 'extensions') property.type,
  ].firstOrNull;
  final code = extensions is InlineObjectNode
      ? [
          for (final property in extensions.object.properties)
            if (property.name == 'code') property.type,
        ].firstOrNull
      : null;
  final values = code is ScalarNode && code.kind == ScalarKind.string
      ? code.inlineEnum?.values
      : null;
  if (values == null || values.isEmpty) {
    throw PrinterError(
      '$where: no `extensions.code` stating its codes as a set of strings',
    );
  }
  return [
    for (final value in values)
      if (value is String)
        value
      else
        throw PrinterError('$where.extensions.code: `$value` is no string'),
  ];
}

/// The members of the Data API's `ErrorCode`, in the SDL's order.
List<String> _dataCodes(Model model) {
  final enumeration = [
    for (final candidate in model.data.enums)
      if (candidate.name == 'ErrorCode') candidate,
  ].firstOrNull;
  if (enumeration == null || enumeration.members.isEmpty) {
    throw PrinterError(
      'data.enums: no `ErrorCode`, which states the codes a Data API error carries',
    );
  }
  return [for (final member in enumeration.members) member.name];
}

/// [titles] as a sentence lists them: `a`, `a and b`, `a, b and c`.
String _joined(List<String> titles) => titles.length < 2
    ? titles.join()
    : '${titles.sublist(0, titles.length - 1).join(', ')} and ${titles.last}';
