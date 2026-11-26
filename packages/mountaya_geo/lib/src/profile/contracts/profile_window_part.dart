/// What a drag over a profile's navigator moves: one end of the window, or
/// the window whole.
enum ProfileWindowPart {
  /// The window's start, its end standing.
  start,

  /// The window's end, its start standing.
  end,

  /// The whole window, its span kept.
  whole,
}
