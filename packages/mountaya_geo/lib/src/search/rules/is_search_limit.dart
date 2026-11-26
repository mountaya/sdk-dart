/// The most results a round of a search asks for, the ceiling the Data API
/// holds a search's `limit` to and the one a viewport-restricted search shares
/// (`geo.search.query`).
const int searchLimitMax = 50;

/// Whether [limit] is a cap a search round may ask for: a whole number from 1
/// to [searchLimitMax] (`geo.search.query`).
///
/// A search refuses any other before it asks a round, rather than sending one
/// the API refuses; a cap that is no whole number is one an `int` cannot hold.
bool isSearchLimit(int limit) => limit >= 1 && limit <= searchLimitMax;
