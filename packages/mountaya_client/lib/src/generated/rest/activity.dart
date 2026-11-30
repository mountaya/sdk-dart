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
import 'activity_capabilities.dart';
import 'activity_slug.dart';
import 'locales.dart';

/// An outdoor activity type with its capabilities.
final class Activity {
  /// Creates an `Activity` from the properties it is given.
  const Activity({
    required this.capabilities,
    required this.id,
    required this.locales,
    required this.slug,
  });

  /// What the routing engine can do for this activity. Read it before offering
  /// a mode: an activity that cannot be routed accepts linestring segments
  /// only, and a client that offers directions anyway produces a request the
  /// server refuses.
  final ActivityCapabilities capabilities;

  /// Unique identifier of the activity.
  final core.String id;

  /// The activity's display name per language. Render from here rather than
  /// from `slug`: the slug is a stable identifier and is not translated.
  final Locales locales;

  /// Stable identifier for the activity, the same on every surface and safe to
  /// store. `id` is the value operations take; this is the value a human reads
  /// in a URL or a config file.
  final ActivitySlug slug;

  /// Reads an `Activity` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Activity fromJson(core.Object? json) {
    final map = wire.object(json);
    return Activity(
      capabilities: wire.field(
        map,
        'capabilities',
        ActivityCapabilities.fromJson,
      ),
      id: wire.field(map, 'id', wire.string),
      locales: wire.field(map, 'locales', Locales.fromJson),
      slug: wire.field(map, 'slug', ActivitySlug.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'capabilities': capabilities.toJson(),
    'id': id,
    'locales': locales.toJson(),
    'slug': slug,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Activity &&
          other.capabilities == capabilities &&
          other.id == id &&
          other.locales == locales &&
          other.slug == slug);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([capabilities, id, locales, slug]);
}
