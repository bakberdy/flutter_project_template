import 'package:equatable/equatable.dart';

/// The answer to a deletion request.
class DeletionRecord extends Equatable {
  const DeletionRecord({required this.dueOn});

  /// The latest date the account and its data are erased.
  final DateTime dueOn;

  @override
  List<Object?> get props => [dueOn];
}
