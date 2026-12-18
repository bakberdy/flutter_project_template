import 'package:equatable/equatable.dart';

/// What deleting the account does: the days until the personal data is
/// erased.
class DeletionPreview extends Equatable {
  const DeletionPreview({required this.erasureDays});

  final int erasureDays;

  @override
  List<Object?> get props => [erasureDays];
}
