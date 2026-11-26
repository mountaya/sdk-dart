import '../contracts/layers_panel_choice.dart';
import '../contracts/layers_panel_mark.dart';
import '../contracts/layers_panel_press.dart';
import '../contracts/layers_panel_row.dart';

/// What a press on [row] of a layers picker's section making [choice] asks
/// for (`geo.layers.picker-rows`): the report of the entry where the row shows
/// its lock, which selects nothing, and otherwise the command of the row's
/// choice with its slug, which the layers selection carries out
/// (`LayersSelectionEngine`).
LayersPanelPress layersPanelPress(
  LayersPanelChoice choice,
  LayersPanelRow row,
) => row.mark == LayersPanelMark.lock
    ? LayersPanelPress.locked(row.slug)
    : LayersPanelPress.command(choice: choice, slug: row.slug);
