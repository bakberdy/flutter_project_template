import 'package:equatable/equatable.dart';

/// The answer to a deletion request: the latest date of erasure.
class DeletionRequested extends Equatable {
  const DeletionRequested({required this.dueOn});

  final DateTime dueOn;

  @override
  List<Object?> get props => [dueOn];
}
