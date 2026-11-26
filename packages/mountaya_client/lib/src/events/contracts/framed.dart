/// What one record of a `text/event-stream` body is once the framer has ended it: a record that
/// carried data, or one that carried an `id:` and no data.
library;

import 'package:meta/meta.dart';

part 'framed_position.dart';
part 'framed_record.dart';

/// One ended record of an event stream's body.
sealed class Framed {
  const Framed();
}
