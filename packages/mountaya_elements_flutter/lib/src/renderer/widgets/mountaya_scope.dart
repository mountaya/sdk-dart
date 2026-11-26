import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../engines/prepare_format_date_time_once.dart';

/// The scope every element below it reads (SPEC.md section 8): the language and words the
/// elements speak and the glyph sets they draw with, Geo's [ElementsScope], and the
/// [ElementTokens] they paint with under the [ThemeScheme] in force.
///
/// A [MountayaScope] nested inside another narrows the outer scope through `scopeOf`: what
/// [statement] leaves unstated is the outer scope's. [tokens] and [scheme] replace the outer
/// ones where given. Where no [MountayaScope] stands above a widget, [of] answers
/// [ElementsScope.standard], [tokensOf] [ElementTokens.standard], and [schemeOf] the platform's
/// brightness. It carries no client and no engine: those are the app's to hand each widget.
final class MountayaScope extends StatelessWidget {
  /// A scope over [child], stating what it changes of the scope around it.
  const MountayaScope({
    super.key,
    this.statement = const ElementsScopeStatement(),
    this.tokens,
    this.scheme,
    required this.child,
  });

  /// What this scope states of the language, the words and the glyph sets.
  final ElementsScopeStatement statement;

  /// The tokens the elements below paint with, the outer ones where `null`.
  final ElementTokens? tokens;

  /// The colour scheme the tokens are read under, the outer one where `null`.
  final ThemeScheme? scheme;

  /// The subtree the scope stands over.
  final Widget child;

  /// The elements' scope in force at [context].
  static ElementsScope of(BuildContext context) =>
      _ScopeData.maybeOf(context)?.scope ?? ElementsScope.standard;

  /// The tokens in force at [context].
  static ElementTokens tokensOf(BuildContext context) =>
      _ScopeData.maybeOf(context)?.tokens ?? ElementTokens.standard;

  /// The colour scheme in force at [context]: the one a scope states, else the platform's
  /// brightness as the app's `MediaQuery` reports it.
  static ThemeScheme schemeOf(BuildContext context) {
    if (_ScopeData.maybeOf(context)?.scheme case final scheme?) return scheme;
    return MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark
        ? ThemeScheme.dark
        : ThemeScheme.light;
  }

  @override
  Widget build(BuildContext context) {
    // The dates the elements write are prepared once the first frame is drawn.
    prepareFormatDateTimeOnce();
    final outer = _ScopeData.maybeOf(context);
    return _ScopeData(
      scope: scopeOf(outer?.scope ?? ElementsScope.standard, statement),
      tokens: tokens ?? outer?.tokens ?? ElementTokens.standard,
      scheme: scheme ?? outer?.scheme,
      child: child,
    );
  }
}

final class _ScopeData extends InheritedWidget {
  const _ScopeData({
    required this.scope,
    required this.tokens,
    required this.scheme,
    required super.child,
  });

  final ElementsScope scope;
  final ElementTokens tokens;
  final ThemeScheme? scheme;

  static _ScopeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScopeData>();

  @override
  bool updateShouldNotify(_ScopeData oldWidget) =>
      scope != oldWidget.scope ||
      tokens != oldWidget.tokens ||
      scheme != oldWidget.scheme;
}
