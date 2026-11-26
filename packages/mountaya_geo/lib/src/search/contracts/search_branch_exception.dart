import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;

/// One branch of a search round the Data API answered as failed: the answer
/// arrived, and its `errors` name the branch (`geo.search.live-round`).
///
/// The API answers the branches that worked beside it, so only that branch's
/// section reads the failure. Two are equal where they name the same branch
/// and say the same.
@immutable
final class SearchBranchException implements Exception {
  /// The failure of [target], why it failed, [code], and the API's sentence for
  /// it, [message], each `null` where the answer states none.
  const SearchBranchException(this.target, {this.code, this.message});

  /// The branch that failed.
  final data_schema.SearchTarget target;

  /// Why the branch failed, the code querying that target alone would have
  /// raised, or `null` where the answer states none.
  final data_schema.ErrorCode? code;

  /// The API's sentence for the failure, in the language the request asked
  /// for, or `null` where the answer states none.
  final String? message;

  @override
  bool operator ==(Object other) =>
      other is SearchBranchException &&
      other.target == target &&
      other.code == code &&
      other.message == message;

  @override
  int get hashCode => Object.hash(target, code, message);

  @override
  String toString() =>
      'SearchBranchException(target: $target, code: $code, message: $message)';
}
