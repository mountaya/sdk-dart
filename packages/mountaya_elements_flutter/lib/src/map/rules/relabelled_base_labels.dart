import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart' show relabelTextField;

import '../contracts/symbol_label.dart';

/// Answers how a map's label [language] relabels its [labels]
/// (`map.style.label-scope`): each symbol layer of the base map, in the order
/// given, with the label `relabelTextField` rewrites its written label to for
/// the language, or `null` where the label is left as written.
///
/// A layer the map placed itself, [isPlaced], is never relabelled and is left
/// out of the answer: it draws from a source the base map knows nothing
/// about, and its `name` is its own. A switch of base map relabels the one it
/// brings in, the map's own layers drawn again over it left as they are.
List<(String, Object?)> relabelledBaseLabels(
  List<SymbolLabel> labels,
  bool Function(String id) isPlaced,
  rest_schema.Language language,
) => [
  for (final label in labels)
    if (!isPlaced(label.id))
      (label.id, relabelTextField(label.textField, language)),
];
