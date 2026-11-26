/// The longest wait a count of seconds an answer names reads as: the most whole seconds a
/// `Duration` holds, 9,223,372,036,854, about 292,000 years.
///
/// A `Duration` holds its microseconds in 64 bits, where both native SDKs hold every count of
/// seconds 64 bits hold, so a longer count reads as this one rather than wrapping into another
/// wait, often a negative one: a wait no budget fits stays a wait no budget fits.
const Duration longestWait = Duration(seconds: 9223372036854);

/// The wait [seconds] names, held to [longestWait].
Duration waitOfSeconds(int seconds) =>
    seconds > longestWait.inSeconds ? longestWait : Duration(seconds: seconds);

/// [wait] lengthened by [more], held to [longestWait] rather than wrapped past what a `Duration`
/// holds.
Duration lengthenedWait(Duration wait, Duration more) =>
    wait > longestWait - more ? longestWait : wait + more;
