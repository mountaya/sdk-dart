/// The HTTP statuses that refuse access, the `refusalStatuses` the access
/// fixture declares: 401 for a credential the API does not accept, 402 for an
/// entitlement the agreement does not include, 403 for a resource the
/// credential may not read.
const List<int> accessRefusalStatuses = [401, 402, 403];

/// Answers the [status] a failure of one of the map's own requests carries
/// where it refuses access, and `null` where it is a fault
/// (`map.events.access-refused`): any other status, a missing tile or a
/// server error, and none at all, a request that never reached the API, are
/// told as failures, which a map recovers from.
int? accessRefusalStatus(int? status) =>
    status != null && accessRefusalStatuses.contains(status) ? status : null;

/// Whether a failure carrying [status] refuses the credential its request
/// carried, a 401 or a 403, where a 402 refuses the organization's
/// entitlement whatever credential asked (`map.events.access-refused`): a
/// refusal of a credential the client no longer sends is told to nobody, and
/// a refusal of the credential at the Tile API's origin has the renderer read
/// the client's credential again.
bool isCredentialRefusal(int? status) => status == 401 || status == 403;
