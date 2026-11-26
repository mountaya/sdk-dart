/// Automatic persisted queries: the digest a Data API document is sent by, and what the transport
/// keeps of a server's support for them (`transport.data.apq-digest`,
/// `transport.data.apq-refusal`).
///
/// The transport reads them, and the barrel publishes none.
library;

export 'contracts/persisted_query_attempt.dart' show PersistedQueryAttempt;
export 'contracts/persisted_query_refusal.dart' show PersistedQueryRefusal;
export 'engines/persisted_query_support.dart' show PersistedQuerySupport;
export 'rules/persisted_query_digest.dart' show persistedQueryDigest;
