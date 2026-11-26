import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('stands the terrains section, with no rows, before the catalogue', () {
    final sections = layersPanelSections(LayersSelection(), 'en');
    expect(sections, [
      LayersPanelSection(
        heading: const LayersPanelHeading.word('layers.terrain'),
        choice: LayersPanelChoice.terrain,
        rows: const [],
      ),
    ]);
  });

  test('reports a press on a row by the mark it shows', () {
    const locked = LayersPanelRow(
      slug: 'slopes',
      label: 'Slope',
      isChecked: true,
      mark: LayersPanelMark.lock,
    );
    const ticked = LayersPanelRow(
      slug: 'slopes',
      label: 'Slope',
      isChecked: true,
      mark: LayersPanelMark.tick,
    );
    expect(
      layersPanelPress(LayersPanelChoice.overlay, locked),
      const LayersPanelPress.locked('slopes'),
    );
    expect(
      layersPanelPress(LayersPanelChoice.overlay, ticked),
      const LayersPanelPress.command(
        choice: LayersPanelChoice.overlay,
        slug: 'slopes',
      ),
    );
  });
}
