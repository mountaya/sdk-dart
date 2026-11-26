/// The names the naming law lets through, each keyed by name and valued by the sentence that
/// makes it true (SPEC.md section 5).
///
/// The gate counts them, prints each with its sentence, and fails on one that names nothing
/// the tree declares, since it would otherwise cover the next declaration to take that name.
const Map<String, String> namingExemptions = {
  'MountayaException':
      'The one prefixed type: a bare `Exception` would shadow dart:core\'s in every file that '
      'imports this SDK (SPEC.md section 5).',
  'onResponse':
      'The client\'s hook told of every answer (SPEC.md section 4) names no widget\'s event and is '
      'outside the handler set, as sdk-kotlin records it (SPEC.md section 5).',
  'MountayaScope':
      'The elements\' own scope, named as both native SDKs name theirs, sdk-kotlin\'s '
      '`MountayaScope` composable and sdk-swift\'s `mountayaScope` modifier, so its accessor reads '
      '`MountayaScope.of(context)`, the one subject one spelling SPEC.md section 5 gives it.',
  'ItinerarySparkline':
      'SPEC.md section 8 names it in the native SDKs\' inventory: it draws an itinerary\'s curve '
      'from the ElevationSeries Geo reads of it, which the vocabulary does not spell with the '
      'subject, as sdk-swift and sdk-kotlin take it.',
  'PreferencesPanel':
      'The units and language picker SPEC.md section 8 names, as both native SDKs do: its subject '
      'is Geo\'s UnitPreferences, and REST\'s Preferences, a Studio user\'s settings, only shares '
      'the word.',
  'onDone':
      'dart:async\'s own `Stream.listen` parameter, which a stream the client returns overrides '
      'and cannot rename; it names no widget\'s event (SPEC.md section 5).',
  'continue_':
      'The navigation key whose id is `continue`, a word Dart reserves, written with the trailing '
      '`_` the printer gives `ManeuverType.continue_` and `dart:io` gives `HttpStatus.continue_`, '
      'so one word reads alike on both enums (SPEC.md section 5).',
  'onPickedChanged':
      'The waypoint table\'s controlled pair of `picked`, the services picked, as both native SDKs '
      'name the value (SPEC.md section 5): `Picked` names the value the pair holds, and `Changed` '
      'the event.',
};

/// Handler words that are a domain's verbs rather than events the closed set covers, each named
/// by SPEC.md section 5: a domain verb naming an action is fine, a synonym of a verb in the set
/// is not.
const Map<String, String> domainHandlerVerbs = {
  'Merge': 'SPEC.md section 5 names `onMerge` a domain verb naming an action',
};

/// The names SPEC.md section 5 refuses outright, each with what stands instead.
const Map<String, String> refusedNames = {
  'ElevationProfileWidget': '`Widget` is the class every widget extends, not what it is on screen; it is `ItineraryProfile`',
  'MapEditController':
      '`Controller` means `Engine`: an edit engine under `engines`',
  'MountayaNavigationScreen':
      'a prefix the package already says, fusing the engine with a screen: `NavigationEngine`, '
      'rendered by `MapView`',
  'MountayaRoutePresentation':
      'a prefix; a route is data the map draws, not a widget: `MapView`',
};
