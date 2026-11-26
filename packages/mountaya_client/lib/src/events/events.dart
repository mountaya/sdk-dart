/// Event streams: what a stream method returns, the frames it hands on, and the records a stream
/// opened by its declaration carries (SPEC.md section 4).
library;

export 'contracts/event_frame.dart' show EventFrame;
export 'contracts/event_record.dart' show EventRecord;
export 'contracts/event_stream.dart'
    show CollaborationStreamReading, EventStream;
