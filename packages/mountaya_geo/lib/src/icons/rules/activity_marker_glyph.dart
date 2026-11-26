import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/glyph_set.dart';

/// The namespace an activity's silhouette opens with in an icon set, so an
/// activity's slug never names a waypoint's icon and one marker is never drawn
/// as another.
const String activityMarkerPrefix = 'activity-';

/// The name of the glyph that draws the silhouette of the activity whose slug
/// is [activity] inside a marker in [set], `activity-` then its slug,
/// `hiking-and-trail` as `activity-hiking-and-trail`, or `null` where the set
/// holds no such glyph or the slug is empty (`geo.icons.resolution`).
///
/// An activity is looked up under its prefix alone, so a glyph the set holds
/// under the bare slug is no activity's. `null` rather than a fallback: the
/// caller knows what its own marker means and chooses a pin, and an activity
/// whose artwork a set does not carry takes the same path.
///
/// A Data API slug spells the same words, so it is read here as
/// `rest_schema.ActivitySlug(slug)`.
String? activityMarkerGlyph(rest_schema.ActivitySlug activity, GlyphSet set) {
  if (activity.isEmpty) return null;
  final glyph = '$activityMarkerPrefix$activity';
  return set.markup.containsKey(glyph) ? glyph : null;
}
