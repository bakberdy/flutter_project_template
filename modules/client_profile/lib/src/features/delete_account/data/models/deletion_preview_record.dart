import 'package:equatable/equatable.dart';

/// What deleting the account does, as the data source reports it.
class DeletionPreviewRecord extends Equatable {
  const DeletionPreviewRecord({required this.erasureDays});

  /// Days from the request until the personal data is erased.
  final int erasureDays;

  @override
  List<Object?> get props => [erasureDays];
}
