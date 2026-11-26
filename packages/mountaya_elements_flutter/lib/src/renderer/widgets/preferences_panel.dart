import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/engines/map_engine.dart';
import '../rules/scope_word.dart';
import 'panel_card.dart';
import 'panel_card_grid.dart';
import 'panel_heading.dart';
import 'panel_surface.dart';

/// The units and language picker, Geo's `preferenceChoices`: the length
/// system, the form a travel rate takes, the slope notation, the temperature
/// scale and the label language, in that order, each option in the order the
/// contract lists it, a unit by its word and a language by its own name.
///
/// ```dart
/// PreferencesPanel(
///   preferences: units,
///   onPreferencesChanged: (next) => setState(() => units = next),
///   map: map,
/// )
/// ```
///
/// It holds no set of its own: units are the app's concern, read by surfaces
/// a picker cannot see, so [preferences] is the app's, and a press hands
/// [onPreferencesChanged] the whole set with one preference changed
/// (`preferencePress`). A language is the map's concern too, so a press on
/// one also relabels [map] (`MapEngine.setLabelLanguage`). A language is
/// ticked as the map reads the set's tag, so one holding `fr-CA` ticks
/// French. Each option is a card, `ElementLayout.panelPreferenceCardColumns`
/// to a row, as the embed's panel offers it, by Geo's `panelLayoutOf`, under the
/// title row `controls.preferences`. Its words are the scope's `preferences`
/// section, each replaced by [strings] where it names the word's path.
final class PreferencesPanel extends StatelessWidget {
  /// The picker of [preferences].
  const PreferencesPanel({
    super.key,
    required this.preferences,
    required this.onPreferencesChanged,
    this.map,
    this.strings,
  });

  /// The set the picker shows.
  final UnitPreferences preferences;

  /// Called with the set a press asks for.
  final ValueChanged<UnitPreferences> onPreferencesChanged;

  /// The map a press on a language relabels, or `null` for none.
  final MapEngine? map;

  /// Words replacing the scope's, keyed by their path, `preferences.length`.
  final Map<String, String>? strings;

  void _select(PreferenceValue value) {
    final press = preferencePress(preferences, value);
    onPreferencesChanged(press.next);
    if (press.relabel case final language?) map?.setLabelLanguage(language);
  }

  @override
  Widget build(BuildContext context) => PanelSurface(
    title: scopeWord(context, 'controls.preferences', strings),
    children: [
      for (final choice in preferenceChoices(preferences))
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PanelHeading(
              text: scopeWord(
                context,
                'preferences.${choice.field.id}',
                strings,
              ),
            ),
            PanelCardGrid(
              columns: ElementLayout.panelPreferenceCardColumns,
              children: [
                for (final option in choice.options)
                  PanelCard(
                    label: switch (option.label.word) {
                      final word? => scopeWord(
                        context,
                        'preferences.$word',
                        strings,
                      ),
                      null => option.label.name ?? option.value.id,
                    },
                    isChecked: option.isChecked,
                    minHeight: ElementLayout.panelPreferenceCardHeight,
                    onTap: () => _select(option.value),
                  ),
              ],
            ),
          ],
        ),
    ],
  );
}
