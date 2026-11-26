import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  test("every measure is the table's layout, a count of columns whole", () {
    final checkout = ContractCheckout.locate();
    if (checkout == null) {
      if (ContractCheckout.isRequired) fail('the schemas checkout is absent');
      return markTestSkipped('the schemas checkout is absent');
    }
    final separator = Platform.pathSeparator;
    final table =
        jsonDecode(
              File(
                '${checkout.sdk}${separator}elements${separator}tokens.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;
    final printed = <String, num>{
      'panel-layer-card-columns': ElementLayout.panelLayerCardColumns,
      'panel-layer-card-height': ElementLayout.panelLayerCardHeight,
      'panel-layer-card-width': ElementLayout.panelLayerCardWidth,
      'panel-narrow-bottom-inset': ElementLayout.panelNarrowBottomInset,
      'panel-narrow-map-width': ElementLayout.panelNarrowMapWidth,
      'panel-picture-height': ElementLayout.panelPictureHeight,
      'panel-picture-height-narrow': ElementLayout.panelPictureHeightNarrow,
      'panel-preference-card-columns': ElementLayout.panelPreferenceCardColumns,
      'panel-preference-card-height': ElementLayout.panelPreferenceCardHeight,
      'panel-preference-card-width': ElementLayout.panelPreferenceCardWidth,
      'panel-width': ElementLayout.panelWidth,
      'readout-width': ElementLayout.readoutWidth,
      'watermark-inset': ElementLayout.watermarkInset,
      'watermark-width': ElementLayout.watermarkWidth,
    };

    expectAgrees(printed, table['layout']);
    expect(ElementLayout.panelLayerCardColumns, isA<int>());
    expect(ElementLayout.panelPreferenceCardColumns, isA<int>());
  });
}
