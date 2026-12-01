// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'locale_map.dart';

/// Localized text for a tile legend, keyed by language code. Each language maps
/// to a set of named strings (see LocaleMap); a language is null when no
/// translation is provided for it.
final class Locales {
  /// Creates a `Locales` from the properties it is given.
  const Locales({
    required this.de,
    required this.en,
    required this.es,
    required this.fr,
    required this.it,
    required this.ja,
    required this.zh,
  });

  /// The German strings for this legend. Null when the legend carries no German
  /// translation, which is the case a client falls back from rather than
  /// renders.
  final LocaleMap? de;

  /// The English strings for this legend. Null when the legend carries no
  /// English translation, which is the case a client falls back from rather
  /// than renders.
  final LocaleMap? en;

  /// The Spanish strings for this legend. Null when the legend carries no
  /// Spanish translation, which is the case a client falls back from rather
  /// than renders.
  final LocaleMap? es;

  /// The French strings for this legend. Null when the legend carries no French
  /// translation, which is the case a client falls back from rather than
  /// renders.
  final LocaleMap? fr;

  /// The Italian strings for this legend. Null when the legend carries no
  /// Italian translation, which is the case a client falls back from rather
  /// than renders.
  final LocaleMap? it;

  /// The Japanese strings for this legend. Null when the legend carries no
  /// Japanese translation, which is the case a client falls back from rather
  /// than renders.
  final LocaleMap? ja;

  /// The Chinese strings for this legend. Null when the legend carries no
  /// Chinese translation, which is the case a client falls back from rather
  /// than renders.
  final LocaleMap? zh;

  /// Reads a `Locales` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Locales fromJson(core.Object? json) {
    final map = wire.object(json);
    return Locales(
      de: wire.fieldOrNull(map, 'de', wire.mapOf(wire.nullableOf(wire.string))),
      en: wire.fieldOrNull(map, 'en', wire.mapOf(wire.nullableOf(wire.string))),
      es: wire.fieldOrNull(map, 'es', wire.mapOf(wire.nullableOf(wire.string))),
      fr: wire.fieldOrNull(map, 'fr', wire.mapOf(wire.nullableOf(wire.string))),
      it: wire.fieldOrNull(map, 'it', wire.mapOf(wire.nullableOf(wire.string))),
      ja: wire.fieldOrNull(map, 'ja', wire.mapOf(wire.nullableOf(wire.string))),
      zh: wire.fieldOrNull(map, 'zh', wire.mapOf(wire.nullableOf(wire.string))),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'de': de,
    'en': en,
    'es': es,
    'fr': fr,
    'it': it,
    'ja': ja,
    'zh': zh,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Locales &&
          wire.same(other.de, de) &&
          wire.same(other.en, en) &&
          wire.same(other.es, es) &&
          wire.same(other.fr, fr) &&
          wire.same(other.it, it) &&
          wire.same(other.ja, ja) &&
          wire.same(other.zh, zh));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    wire.hashOf(de),
    wire.hashOf(en),
    wire.hashOf(es),
    wire.hashOf(fr),
    wire.hashOf(it),
    wire.hashOf(ja),
    wire.hashOf(zh),
  ]);
}
