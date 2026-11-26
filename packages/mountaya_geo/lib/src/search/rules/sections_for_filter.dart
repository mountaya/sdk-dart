import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_filter.dart';

/// The sections of [sections], each named by its search target and listed in
/// the order they render, that [filter] shows, in that same order
/// (`geo.search.filters`): a list that renders its sections in one order keeps
/// it under every filter.
///
/// A target the filter does not show, one this build does not know among them,
/// is left out.
List<data_schema.SearchTarget> sectionsForFilter(
  List<data_schema.SearchTarget> sections,
  SearchFilter filter,
) => [
  for (final section in sections)
    if (filter.targets.contains(section)) section,
];
