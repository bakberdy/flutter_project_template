import 'package:equatable/equatable.dart';

/// What deleting the account does: the working days until the personal data
/// is erased.
class DeletionPreview extends Equatable {
  const DeletionPreview({required this.erasureWorkingDays});

  final int erasureWorkingDays;

  @override
  List<Object?> get props => [erasureWorkingDays];
}
