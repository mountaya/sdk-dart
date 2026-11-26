import 'dart:async';

import '../contracts/location_source.dart';

/// A source over an app's own stream of positions, `LocationSource.fromStream`: each position
/// the stream emits between a start and a stop is stated.
///
/// It listens to the stream on each [start] and cancels its subscription on [stop], so the app's
/// stream runs only while a navigation does. A position the engine refuses, the [ArgumentError]
/// it throws, and each error on the stream are told to [onError], and reading goes on with the
/// next position, as `sdk-swift`'s `StreamLocationSource` reads on; with no [onError], each
/// reaches the zone the source was started in as an uncaught error, and reading goes on all the
/// same.
final class StreamLocationSource extends LocationSource {
  /// Creates a source over [positions], telling [onError] each position the engine refuses and
  /// each error on the stream.
  StreamLocationSource(this.positions, {this.onError});

  /// The app's positions, `[longitude, latitude]` in degrees.
  final Stream<List<double>> positions;

  /// Called with each position the engine refuses and each error on [positions], or `null`
  /// to leave each to the zone the source was started in.
  final void Function(Object error)? onError;

  StreamSubscription<List<double>>? _subscription;

  @override
  void start(void Function(List<double> position) deliver) {
    if (_subscription != null) return;
    final told = onError;
    _subscription = told == null
        ? positions.listen(deliver)
        : positions.listen((position) {
            try {
              deliver(position);
            } on ArgumentError catch (refused) {
              told(refused);
            }
          }, onError: told);
  }

  @override
  void stop() {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
  }
}
