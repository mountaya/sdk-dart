import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../widgets/mountaya_scope.dart';

/// The word at [path] an element at [context] speaks, its section and its
/// key joined by dots, `controls.zoomIn`: the one the element's own
/// [strings] name, else the scope's (`ElementsScope.word`).
String scopeWord(
  BuildContext context,
  String path,
  Map<String, String>? strings,
) => strings?[path] ?? MountayaScope.of(context).word(path);

/// The counted word at [path] for [count] an element speaks: the element's own [strings]
/// template filled with the count written in [scope]'s locale, else [scope]'s word in the form its
/// language counts [count] by (`countedText`), or `null` where the scope holds no counted word
/// there.
String? countedScopeWord(
  ElementsScope scope,
  String path,
  int count,
  Map<String, String>? strings,
) {
  if (strings?[path] case final template?) {
    return filledText(
      template,
      formatNumber(count.toDouble(), scope.locale, maximumFractionDigits: 0),
    );
  }
  Object? node = scope.words;
  for (final key in path.split('.')) {
    if (node is! Map<String, Object?>) return null;
    node = node[key];
  }
  return countedText(node, count, scope.language);
}
