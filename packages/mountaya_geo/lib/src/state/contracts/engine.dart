/// The one shape every headless engine has (SPEC.md section 8): its state read synchronously,
/// every change told in order, and an end its owner calls.
///
/// A broadcast stream hands a listener that arrives late nothing, so a reader takes [state]
/// first and then listens to [subscribe]'s stream; the Flutter packages' `asValueListenable()` does both.
abstract interface class Engine<S> {
  /// The state the engine holds now.
  S get state;

  /// Every change of [state], in order, to every listener.
  Stream<S> subscribe();

  /// Ends the engine: its streams close, and it reports nothing more.
  ///
  /// Called by whoever constructed it, never by one it was handed to.
  void close();
}
