import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../format/rules/primary_language.dart';
import '../../generated/artwork_drawings.dart';
import '../../generated/element_layout.dart';
import '../contracts/organization_read.dart';
import '../contracts/watermark.dart';
import '../contracts/watermark_page.dart';

/// The artwork of the contract's glyph table the watermark is drawn from.
const String watermarkDrawing = 'watermark';

/// The path of the word the watermark is labelled by.
const String watermarkLabel = 'watermark.label';

/// Mountaya's site in each language it is written in, keyed by REST's
/// `Language`.
const Map<rest_schema.Language, String> watermarkLinks = {
  rest_schema.Language.en: 'https://www.mountaya.com/en/',
  rest_schema.Language.fr: 'https://www.mountaya.com/fr/',
};

/// Mountaya's site in every other language.
const String watermarkRoot = 'https://www.mountaya.com/';

/// The width of the frame the watermark is drawn in, in logical pixels: the
/// contract's layout token `watermark-width`, `ElementLayout.watermarkWidth`,
/// 180.
///
/// It is one of the four names every SDK publishes the frame's extent under,
/// with [watermarkHeight], [watermarkInset] and [watermarkClearance].
const double watermarkWidth = ElementLayout.watermarkWidth;

/// How far the watermark's frame stands from the top-left corner of a map's
/// safe area on both axes, in logical pixels: the contract's layout token
/// `watermark-inset`, `ElementLayout.watermarkInset`, -4, so the empty margin
/// the drawing keeps round the mark falls outside the safe area.
const double watermarkInset = ElementLayout.watermarkInset;

/// The height of the frame the watermark is drawn in, in logical pixels:
/// [watermarkWidth] as tall as the drawing's box proportions it.
final double watermarkHeight = _heightOf(
  artworkDrawings[watermarkDrawing]?.viewBox,
);

/// How far below the top of a map's safe area the watermark's frame ends, in
/// logical pixels: its inset, [watermarkInset], and its [watermarkHeight].
///
/// Nothing of the SDK's own lays over the frame, so a control stack in the
/// map's top-left corner starts below it, and an app laying its own view over
/// that corner keeps it clear the same way.
final double watermarkClearance = watermarkInset + watermarkHeight;

/// Mountaya's own origins, on which a browser's top-level page omits the
/// mark, since a visitor there is already on Mountaya.
const List<String> watermarkFirstPartyOrigins = [
  'https://app.mountaya.com',
  'https://mountaya.com',
  'https://www.mountaya.com',
];

/// The Mountaya watermark a map draws, or `null` where it draws none
/// (`geo.organization.watermark`), by where the read of its organization
/// stands, [read], whether the organization answered holds white label,
/// [whiteLabel], and the [language] the elements' words are in.
///
/// While the read's first attempt is waiting the map draws no mark; once one
/// attempt's time budget has passed with no answer, [OrganizationRead.timedOut],
/// it draws it even while further attempts go on. Once the read answers, it
/// draws the mark unless [whiteLabel] is true. A read that failed draws it,
/// and so does a client holding no publishable key, at once, since it reads
/// nothing. A map this SDK draws is in no browser document, so once its read
/// has answered, white label alone keeps its mark off. Nothing else takes it
/// off, and no prop, option, parameter or slot of an element or an engine
/// hides, removes or replaces it.
///
/// It is the drawing `watermark`, [watermarkWidth] wide and [watermarkHeight]
/// tall, its top-left corner [watermarkInset] from the top-left corner of the
/// map's safe area on both axes, and links to
/// Mountaya's site in English or French, by the language's primary subtag,
/// and to its root in every other language.
Watermark? organizationWatermark(
  OrganizationRead read, {
  required bool whiteLabel,
  required String language,
}) => watermarkOnPage(read, whiteLabel: whiteLabel, language: language);

/// The watermark [organizationWatermark] answers, for a map drawn in the
/// browser document [page], `null` for none.
///
/// The contract states one case a browser's alone: a top-level [page] whose
/// origin is one of [watermarkFirstPartyOrigins], compared whole, draws no
/// mark, since a visitor there is already on Mountaya; a framed page keeps
/// the mark on every origin. No library publishes this form, as `sdk-swift`
/// and `sdk-kotlin` publish none: a map this SDK draws is in no browser
/// document, so `MapView` reads [organizationWatermark], and the conformance
/// runner hands this form each case's page, so every case of the fixture
/// proves the rule itself.
Watermark? watermarkOnPage(
  OrganizationRead read, {
  required bool whiteLabel,
  required String language,
  WatermarkPage? page,
}) {
  if (page != null &&
      page.isTopLevel &&
      watermarkFirstPartyOrigins.contains(page.origin)) {
    return null;
  }
  switch (read) {
    case OrganizationRead.waiting:
      return null;
    case OrganizationRead.answered when whiteLabel:
      return null;
    case OrganizationRead.answered:
    case OrganizationRead.timedOut:
    case OrganizationRead.failed:
    case OrganizationRead.noKey:
      break;
  }
  return Watermark(
    drawing: watermarkDrawing,
    left: watermarkInset,
    top: watermarkInset,
    width: watermarkWidth,
    height: watermarkHeight,
    href:
        watermarkLinks[rest_schema.Language(primaryLanguage(language))] ??
        watermarkRoot,
    label: watermarkLabel,
  );
}

/// The height a drawing of box [box], `[x, y, width, height]`, takes at
/// [watermarkWidth] wide, as wide as it is tall where it states no box.
double _heightOf(List<double>? box) {
  const width = watermarkWidth;
  return box == null || box.length < 4 || box[2] == 0
      ? width
      : width * box[3] / box[2];
}
