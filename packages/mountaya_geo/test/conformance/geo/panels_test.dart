import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

void main() {
  conformance('geo.panels.layout', (c) {
    expectAgrees({
      'layerCardColumns': ElementLayout.panelLayerCardColumns,
      'narrowBottomInset': ElementLayout.panelNarrowBottomInset,
      'narrowMapWidth': ElementLayout.panelNarrowMapWidth,
      'pictureHeight': ElementLayout.panelPictureHeight,
      'pictureHeightNarrow': ElementLayout.panelPictureHeightNarrow,
      'preferenceCardColumns': ElementLayout.panelPreferenceCardColumns,
      'width': ElementLayout.panelWidth,
    }, c.fixture.constants);
    final input = c.inputMap;
    double number(String key) => (input[key] as num).toDouble();
    final layout = panelLayoutOf(
      mapWidth: number('mapWidth'),
      mapHeight: number('mapHeight'),
      topInset: number('topInset'),
    );
    expectAgrees({
      'fill': layout.fills,
      'maxHeight': layout.maxHeight,
      'pictureHeight': layout.pictureHeight,
      'width': layout.width,
    }, c.expect);
  });
}
