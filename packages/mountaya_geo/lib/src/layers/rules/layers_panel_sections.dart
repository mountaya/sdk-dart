import 'package:mountaya_client/tile_schema.dart' as tile_schema;

import '../../i18n/rules/localized_name.dart';
import '../contracts/layers_panel_category.dart';
import '../contracts/layers_panel_choice.dart';
import '../contracts/layers_panel_heading.dart';
import '../contracts/layers_panel_mark.dart';
import '../contracts/layers_panel_row.dart';
import '../contracts/layers_panel_section.dart';
import '../contracts/layers_selection.dart';
import '../contracts/overlay_kind.dart';
import 'find_overlay.dart';
import 'locale_names.dart';

/// The slug of the points-of-interest overlay, an enrichment that its own
/// picker drives (`geo.layers.poi-rows`), so a layers picker never lists it.
const String poisOverlaySlug = 'pois';

/// What a layers picker lists over [selection] (`geo.layers.picker-rows`):
/// up to four sections, in the order of the map studio's layers panel.
///
/// 1. **The terrains**, headed by the word `layers.terrain`, as picture cards
///    in one choice. The section stands while the catalogue is still to be
///    read, with no row.
/// 2. **The enrichments**, headed by `layers.enrichment`, as switches: the
///    overlays of every enrichment category, in the catalogue's order, the
///    points of interest ([poisOverlaySlug]) left to their own picker. The
///    section's category is [enrichmentCategorySlug], and it stands only where
///    it lists a row.
/// 3. **The classic overlays**, headed by `layers.overlays`, as picture cards
///    in one choice across every classic category, shown one category at a
///    time: its `categories` are the classic categories holding an overlay, in
///    the catalogue's order, which a picker switches between where there are
///    two or more, and its rows are the overlays of the one it opens on, its
///    `category`. That is [picked], the category the reader picked last in the
///    switch, where it names one listed; else the first listed holding the
///    selected overlay; else the first listed. A pick naming no category on
///    offer, the enrichment category's included, is no pick. The section
///    stands only where it lists a category.
/// 4. **The time**, headed by `layers.time`, with no row, where the host
///    offers it, [offersTime], its slider laid out by `timeSliderWindow`.
///
/// The split between the enrichments and the classic overlays is the
/// catalogue's, never a preference (`overlayKindOf`): base maps replace one
/// another, classic overlays replace one another across categories, since two
/// of them repaint the same ground, and enrichments stack. A row is named in
/// [language], else in English, else by its slug (`localizedName`), and so is
/// a category. A row is checked where the selection holds its slug, compared
/// exactly, and shows its lock where [isLocked] says the entry is out of the
/// viewer's reach, in place of any tick, else a tick where it is checked.
List<LayersPanelSection> layersPanelSections(
  LayersSelection selection,
  String language, {
  bool Function(String slug)? isLocked,
  String? picked,
  bool offersTime = false,
}) {
  LayersPanelRow row(
    String slug,
    tile_schema.Locales locales, {
    required bool isChecked,
  }) => LayersPanelRow(
    slug: slug,
    label: localizedName(localeNames(locales), slug, language),
    isChecked: isChecked,
    mark: isLocked != null && isLocked(slug)
        ? LayersPanelMark.lock
        : isChecked
        ? LayersPanelMark.tick
        : null,
  );

  final catalogue = selection.catalogue;
  final categories =
      catalogue?.overlays ?? const <tile_schema.CategoryOverlays>[];
  final enrichments = [
    for (final category in categories)
      if (overlayKindOf(category) == OverlayKind.enrichment)
        for (final overlay in category.children)
          if (overlay.slug != poisOverlaySlug)
            row(
              overlay.slug,
              overlay.locales,
              isChecked: selection.enrichments.contains(overlay.slug),
            ),
  ];
  final classics = [
    for (final category in categories)
      if (overlayKindOf(category) == OverlayKind.classic &&
          category.children.isNotEmpty)
        category,
  ];
  final open = classics.isEmpty
      ? null
      : _picked(classics, picked) ??
            _holding(classics, selection.overlay) ??
            classics.first;
  return [
    LayersPanelSection(
      heading: const LayersPanelHeading.word('layers.terrain'),
      choice: LayersPanelChoice.terrain,
      rows: [
        for (final terrain
            in catalogue?.terrains ?? const <tile_schema.Terrain>[])
          row(
            terrain.slug,
            terrain.locales,
            isChecked: terrain.slug == selection.terrain,
          ),
      ],
    ),
    if (enrichments.isNotEmpty)
      LayersPanelSection(
        heading: const LayersPanelHeading.word('layers.enrichment'),
        choice: LayersPanelChoice.enrichment,
        category: enrichmentCategorySlug,
        rows: enrichments,
      ),
    if (open != null)
      LayersPanelSection(
        heading: const LayersPanelHeading.word('layers.overlays'),
        choice: LayersPanelChoice.overlay,
        category: open.slug,
        categories: [
          for (final category in classics)
            LayersPanelCategory(
              slug: category.slug,
              name: localizedName(
                localeNames(category.locales),
                category.slug,
                language,
              ),
            ),
        ],
        rows: [
          for (final overlay in open.children)
            row(
              overlay.slug,
              overlay.locales,
              isChecked: overlay.slug == selection.overlay,
            ),
        ],
      ),
    if (offersTime)
      LayersPanelSection(
        heading: const LayersPanelHeading.word('layers.time'),
        choice: LayersPanelChoice.time,
        rows: const [],
      ),
  ];
}

/// The category of [classics] the reader picked, [picked], or `null` where
/// the pick names none of them.
tile_schema.CategoryOverlays? _picked(
  List<tile_schema.CategoryOverlays> classics,
  String? picked,
) {
  if (picked == null) return null;
  for (final category in classics) {
    if (category.slug == picked) return category;
  }
  return null;
}

/// The first category of [classics] holding the overlay [overlay], or `null`
/// where none is selected or none holds it.
tile_schema.CategoryOverlays? _holding(
  List<tile_schema.CategoryOverlays> classics,
  String? overlay,
) {
  if (overlay == null) return null;
  for (final category in classics) {
    for (final child in category.children) {
      if (child.slug == overlay) return category;
    }
  }
  return null;
}
