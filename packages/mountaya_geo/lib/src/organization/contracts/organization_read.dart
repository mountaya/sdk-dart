/// Where a map's read of its organization stands, which decides its
/// watermark (`geo.organization.watermark`).
///
/// A read waits for one attempt's time budget at most: once that budget has
/// passed with no answer it is [timedOut], and the map draws the mark while
/// the read's further attempts go on. A read that reaches the transport's
/// own time budget fails as any read does, so it is [failed].
enum OrganizationRead {
  /// The read is out, and no answer has come back within one attempt's time
  /// budget: no mark yet.
  waiting,

  /// The read answered with the organization.
  answered,

  /// One attempt's time budget has passed with no answer, the read's further
  /// attempts going on or not: the mark is drawn until a later answer says
  /// the organization holds white label.
  timedOut,

  /// The read failed, or reached the transport's time budget.
  failed,

  /// The map's client holds no publishable key, so it reads nothing.
  noKey,
}
