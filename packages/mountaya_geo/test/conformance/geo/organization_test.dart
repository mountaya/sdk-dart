/// `geo.organization.watermark` is an `api: false` capability: the rule's page
/// form and the origins it reads are a browser's case, which no library
/// publishes (SPEC.md section 8), so its runner reaches the form where it
/// stands.
library;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/organization/contracts/watermark_page.dart';
import 'package:mountaya_geo/src/organization/rules/organization_watermark.dart'
    show watermarkFirstPartyOrigins, watermarkOnPage;
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  conformance('geo.organization.watermark', (c) {
    final drawing = GlyphDrawing.artwork[watermarkDrawing];
    expectAgrees({
      'drawing': watermarkDrawing,
      'firstPartyOrigins': watermarkFirstPartyOrigins,
      'inset': ElementLayout.watermarkInset,
      'label': watermarkLabel,
      'links': watermarkLinks,
      'root': watermarkRoot,
      'viewBox': drawing?.viewBox,
      'width': ElementLayout.watermarkWidth,
    }, c.fixture.constants);
    final input = c.inputMap;
    final read = switch (input['read']) {
      'answered' => OrganizationRead.answered,
      'waiting' => OrganizationRead.waiting,
      'timed-out' => OrganizationRead.timedOut,
      'failed' => OrganizationRead.failed,
      'no-key' => OrganizationRead.noKey,
      final other => fail('`$other` is no read'),
    };
    // A case's page is the browser document the contract states a map in;
    // `MapView` reads the form that takes none, since a Dart map is drawn in
    // no browser document, and the rule answers the case either way.
    final page = switch (input['page']) {
      {'origin': final String origin, 'topLevel': final bool isTopLevel} =>
        WatermarkPage(origin: origin, isTopLevel: isTopLevel),
      null => null,
      final other => fail('`$other` is no page'),
    };
    final mark = watermarkOnPage(
      read,
      whiteLabel: input['whiteLabel'] == true,
      language: input['language'] as String,
      page: page,
    );
    if (page == null) {
      // The published form, which a map in no browser document reads,
      // answers the same mark.
      expect(
        organizationWatermark(
          read,
          whiteLabel: input['whiteLabel'] == true,
          language: input['language'] as String,
        ),
        mark,
      );
    }
    expectAgrees(
      mark == null
          ? null
          : {
              'drawing': mark.drawing,
              'frame': {
                'height': mark.height,
                'width': mark.width,
                'x': mark.left,
                'y': mark.top,
              },
              'href': mark.href,
              'label': mark.label,
            },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
