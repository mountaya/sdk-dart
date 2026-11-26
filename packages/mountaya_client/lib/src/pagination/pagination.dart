/// Pagination: the walk that reads a listing paged by cursor a row at a time, reached through each
/// paged operation's printed `walk` method, through `Mountaya.walk` and through [PageWalk] over a
/// page method (SPEC.md section 4), and the page sizes a walk takes.
library;

export 'engines/page_walk.dart' show PageWalk;
