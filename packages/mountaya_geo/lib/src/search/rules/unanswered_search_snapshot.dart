import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../style/rules/trim_white_space.dart';
import '../contracts/search_section.dart';
import '../contracts/search_section_state.dart';
import '../contracts/search_snapshot.dart';

/// What the query [query] in a search box reads as while the search has not
/// answered it (`geo.search.typing-pause`): the skeleton of the round it is
/// owed, every section of [targets] loading and a round in flight, where the
/// search is live, [isLive], holding a fetch, and the query trims to
/// something; and every section settled with nothing otherwise, a blank query,
/// or one with no fetch to ask it through, owing no round.
///
/// Either way no round is settled and no fall back is noted, and it names the
/// query trimmed as a round asks it.
SearchSnapshot unansweredSearchSnapshot(
  String query, {
  required bool isLive,
  required List<data_schema.SearchTarget> targets,
}) {
  final asked = trimWhiteSpace(query);
  final asks = isLive && asked.isNotEmpty;
  final state = asks ? SearchSectionState.loading : SearchSectionState.settled;
  return SearchSnapshot(
    query: asked,
    isSearching: asks,
    sections: [
      for (final target in targets) SearchSection(id: target, state: state),
    ],
  );
}
