import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/organization/contracts/watermark_page.dart';
import 'package:mountaya_geo/src/organization/rules/organization_watermark.dart'
    show watermarkOnPage;
import 'package:test/test.dart';

void main() {
  test('the mark links by the primary language subtag, the root otherwise', () {
    String? href(String language) => organizationWatermark(
      OrganizationRead.noKey,
      whiteLabel: true,
      language: language,
    )?.href;

    expect(href('fr-CA'), 'https://www.mountaya.com/fr/');
    expect(href('EN'), 'https://www.mountaya.com/en/');
    expect(href('frr'), 'https://www.mountaya.com/');
  });

  test('white label keeps the mark off only once the read answered', () {
    expect(
      organizationWatermark(
        OrganizationRead.failed,
        whiteLabel: true,
        language: 'en',
      ),
      isNotNull,
    );
    expect(
      organizationWatermark(
        OrganizationRead.answered,
        whiteLabel: true,
        language: 'en',
      ),
      isNull,
    );
  });

  test('a read past one attempt draws the mark, a waiting one does not', () {
    expect(
      organizationWatermark(
        OrganizationRead.waiting,
        whiteLabel: false,
        language: 'en',
      ),
      isNull,
    );
    final mark = organizationWatermark(
      OrganizationRead.timedOut,
      whiteLabel: true,
      language: 'en',
    );
    expect(mark, isNotNull);
    expect(mark?.top, ElementLayout.watermarkInset);
    expect(mark?.height, watermarkHeight);
    expect(watermarkClearance, closeTo(71.65217391304348, 1e-9));
  });

  test("the frame's extent is published under the four names every SDK "
      'publishes it under, the layout tokens beside them', () {
    expect(watermarkWidth, 180);
    expect(watermarkWidth, ElementLayout.watermarkWidth);
    expect(watermarkInset, -4);
    expect(watermarkInset, ElementLayout.watermarkInset);
    expect(watermarkHeight, closeTo(180 * 58 / 138, 1e-9));
    expect(watermarkClearance, watermarkInset + watermarkHeight);
    final mark = organizationWatermark(
      OrganizationRead.noKey,
      whiteLabel: false,
      language: 'en',
    );
    expect(mark?.left, watermarkInset);
    expect(mark?.top, watermarkInset);
    expect(mark?.width, watermarkWidth);
    expect(mark?.height, watermarkHeight);
  });

  test('a top-level page on a first-party origin alone omits the mark', () {
    Watermark? on(String origin, {required bool isTopLevel}) => watermarkOnPage(
      OrganizationRead.failed,
      whiteLabel: false,
      language: 'en',
      page: WatermarkPage(origin: origin, isTopLevel: isTopLevel),
    );

    expect(on('https://app.mountaya.com', isTopLevel: true), isNull);
    expect(on('https://app.mountaya.com', isTopLevel: false), isNotNull);
    expect(on('https://studio.mountaya.com', isTopLevel: true), isNotNull);
    expect(
      organizationWatermark(
        OrganizationRead.failed,
        whiteLabel: false,
        language: 'en',
      ),
      isNotNull,
    );
  });
}
