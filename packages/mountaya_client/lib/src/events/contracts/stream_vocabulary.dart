/// The vocabulary a stream's events are read by, which decides how the stream is read
/// (`transport.events.terminal`, `transport.events.reconnect`).
enum StreamVocabulary {
  /// An agent run's union, `AgentRunEvent`: the stream ends on `done`.
  agentRun,

  /// The collaboration union, `CollabStreamEvent`: an editor stream or a list stream, which reads
  /// its snapshots, its live frames and its change frames apart.
  collaboration,

  /// None the client knows: the stream is read as a feed, which no event ends, every record's id
  /// moving the position.
  none,
}
