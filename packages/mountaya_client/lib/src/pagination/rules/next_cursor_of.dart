/// Returns the cursor of the page after the one [metadata] describes, its
/// `extensions.metadata.pagination.next_cursor`, or `null` on the last page or where it names
/// none.
String? nextCursorOf(Object? metadata) {
  if (metadata is! Map<String, Object?>) return null;
  final pagination = metadata['pagination'];
  if (pagination is! Map<String, Object?>) return null;
  final next = pagination['next_cursor'];
  return next is String ? next : null;
}
