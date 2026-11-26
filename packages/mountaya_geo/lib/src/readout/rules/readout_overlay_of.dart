import 'package:mountaya_client/tile_schema.dart' as tile_schema;

import '../../i18n/rules/localized_name.dart';
import '../../layers/contracts/layers.dart';
import '../../layers/contracts/overlay_kind.dart';
import '../../layers/rules/find_overlay.dart';
import '../../layers/rules/locale_names.dart';
import '../contracts/readout_overlay.dart';

/// The classic overlay of slug [slug] in [catalogue] as a readout states it
/// (`geo.readout.rows`): its slug, its name for a reader of [language], read
/// as `localizedName` reads a catalogue entry's, and whether its tiles are
/// vector tiles, whose features state a band; or `null` where the catalogue
/// holds no classic overlay of that slug.
ReadoutOverlay? readoutOverlayOf(
  Layers catalogue,
  String slug,
  String language,
) {
  final found = findOverlay(catalogue, slug, kind: OverlayKind.classic);
  if (found == null) return null;
  return ReadoutOverlay(
    slug: slug,
    name: localizedName(localeNames(found.locales), slug, language),
    vector: found.content_type == tile_schema.OverlayContentType.protobuf,
  );
}
