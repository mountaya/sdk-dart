import 'package:meta/meta.dart';

/// How one section of a search stands (`geo.search.live-round`): [loading]
/// while its branch is in flight, [settled] once it answered, or failed, with
/// the [failure] it failed with.
///
/// It stands per section, since the branches fail apart: the API answers the
/// ones that worked and reports the ones that did not, so a points-of-interest
/// outage leaves the itineraries beside it as they are. Two failed states are
/// equal where they hold the very same failure.
@immutable
final class SearchSectionState {
  const SearchSectionState._({
    required this.isLoading,
    required this.isSettled,
    this.failure,
  });

  /// A branch that failed, holding why: what the search's fetch failed with,
  /// or a `SearchBranchException` where the Data API answered the branch as
  /// failed.
  const SearchSectionState.failed(Object failure)
    : this._(isLoading: false, isSettled: false, failure: failure);

  /// A branch in flight.
  static const SearchSectionState loading = SearchSectionState._(
    isLoading: true,
    isSettled: false,
  );

  /// A branch that answered, with its rows or with none.
  static const SearchSectionState settled = SearchSectionState._(
    isLoading: false,
    isSettled: true,
  );

  /// Whether the branch is in flight.
  final bool isLoading;

  /// Whether the branch answered.
  final bool isSettled;

  /// Why the branch failed, or `null` for a branch that did not.
  final Object? failure;

  @override
  bool operator ==(Object other) =>
      other is SearchSectionState &&
      other.isLoading == isLoading &&
      other.isSettled == isSettled &&
      identical(other.failure, failure);

  @override
  int get hashCode =>
      Object.hash(isLoading, isSettled, identityHashCode(failure));

  @override
  String toString() => switch (failure) {
    final failure? => 'SearchSectionState.failed($failure)',
    null when isLoading => 'SearchSectionState.loading',
    null => 'SearchSectionState.settled',
  };
}
