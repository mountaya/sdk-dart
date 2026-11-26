import '../../style/rules/trim_white_space.dart';

/// Whether a search box shows its result list: the focus stands in the box,
/// [hasFocus], over a [query] the reader has not dismissed, [isDismissed].
///
/// A query of white space alone shows no list, the white space being the set
/// [trimWhiteSpace] trims, so a box the reader cleared or only spaced shows
/// none. A pick dismisses the list, and the next keystroke or the focus
/// coming back to the box lifts that, which the box itself tracks.
bool isSearchListShown({
  required bool hasFocus,
  required String query,
  required bool isDismissed,
}) => hasFocus && trimWhiteSpace(query).isNotEmpty && !isDismissed;
