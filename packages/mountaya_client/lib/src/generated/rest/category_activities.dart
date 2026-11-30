// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity.dart';
import 'locales.dart';

/// A named group of activities in the built-in activity catalog. The group is
/// not itself selectable: `children` holds the activities a caller can pick,
/// and `locales` carries the group's display name per language.
final class CategoryActivities {
  /// Creates a `CategoryActivities` from the properties it is given.
  const CategoryActivities({
    required this.children,
    required this.id,
    required this.locales,
    required this.slug,
  });

  /// The activities in this group. These are the selectable entries; the group
  /// itself is not.
  final core.List<Activity> children;

  /// Identifier of the activity group.
  final core.String id;

  /// The category's display name per language. Render from here rather than
  /// from `slug`: the slug is a stable identifier and is not translated.
  final Locales locales;

  /// Stable, URL-safe identifier of the activity group. Unlike the display name
  /// in `locales`, it does not change between languages or releases. Lowercase
  /// letters, digits and single hyphens, the same shape every slug on this
  /// surface carries.
  final core.String slug;

  /// Reads a `CategoryActivities` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static CategoryActivities fromJson(core.Object? json) {
    final map = wire.object(json);
    return CategoryActivities(
      children: wire.field(map, 'children', wire.listOf(Activity.fromJson)),
      id: wire.field(map, 'id', wire.string),
      locales: wire.field(map, 'locales', Locales.fromJson),
      slug: wire.field(map, 'slug', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'children': [for (final e0 in children) e0.toJson()],
    'id': id,
    'locales': locales.toJson(),
    'slug': slug,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CategoryActivities &&
          wire.same(other.children, children) &&
          other.id == id &&
          other.locales == locales &&
          other.slug == slug);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(children), id, locales, slug]);
}
