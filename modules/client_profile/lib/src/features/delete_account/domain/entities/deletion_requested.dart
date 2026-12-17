import 'package:equatable/equatable.dart';

/// The answer to a deletion request: the latest date of erasure (BRQ-02 R7,
/// "at the latest").
class DeletionRequested extends Equatable {
  const DeletionRequested({required this.dueOn});

  final DateTime dueOn;

  @override
  List<Object?> get props => [dueOn];
}
