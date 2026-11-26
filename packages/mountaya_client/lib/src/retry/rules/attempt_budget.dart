import 'package:meta/meta.dart';

import '../../errors/contracts/mountaya_exception.dart';

/// A client's budget for each attempt where it states none, its `timeout`: the value `Mountaya`'s
/// signature states, which no library a consumer imports publishes by this name.
@internal
const Duration defaultTimeout = Duration(seconds: 30);

/// What an operation's own budget is widened by, so the API's own 504 arrives before the client
/// gives up on it and a write the API is still running is not abandoned for a repeat.
const Duration attemptBudgetMargin = Duration(seconds: 5);

/// Returns one attempt's budget (`transport.timeout.budget`): the call's own where it names one,
/// so a caller can wait less or more than the API would, and otherwise the larger of the client's
/// and the operation's own budget plus [attemptBudgetMargin].
///
/// An operation that declares none, as an event stream does, takes the client's.
Duration attemptBudget({
  required Duration? call,
  required Duration client,
  required Duration? operation,
}) {
  if (call != null) return call;
  if (operation == null) return client;
  final widened = operation + attemptBudgetMargin;
  return widened > client ? widened : client;
}

/// Refuses a budget of zero or less, which no attempt fits in, naming it as [part].
void checkAttemptBudget(Duration budget, String part) {
  if (budget <= Duration.zero) {
    throw ConfigurationException(
      '$part is a time budget, and one of zero or less fits no attempt.',
    );
  }
}
