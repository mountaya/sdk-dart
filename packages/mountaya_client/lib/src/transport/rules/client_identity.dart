import '../../generated/package_version.dart';

/// The header every request names the SDK that made it in (`sdk/SPEC.md` section 1).
///
/// It is a header of Mountaya's own rather than `User-Agent`, which a browser page cannot
/// set.
const String clientIdentityHeader = 'X-Mountaya-Client';

/// What every request carries as [clientIdentityHeader]: this SDK's language and the packages' own
/// version, [packageVersion], never the contract tag it speaks.
///
/// It rides every request the transport makes, an operation that takes no credential and every
/// event stream's open included, and every request a map makes to the Tile API with the headers
/// `Mountaya.mapRequestHeaders` answers. It is the client's, as `Accept-Language` is: no method
/// takes it as an argument, and a call made by its declaration may not set it.
const String clientIdentity = 'mountaya-dart/$packageVersion';
