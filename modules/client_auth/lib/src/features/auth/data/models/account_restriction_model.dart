import 'package:equatable/equatable.dart';

enum RestrictionKind { suspended, banned }

/// A sign-in that works but with a restricted account.
class AccountRestrictionModel extends Equatable {
  const AccountRestrictionModel({
    required this.kind,
    this.reason,
    this.blockedUntil,
  });

  final RestrictionKind kind;

  /// Already localized for the person.
  final String? reason;

  /// Null for a restriction without an end.
  final DateTime? blockedUntil;

  @override
  List<Object?> get props => [kind, reason, blockedUntil];
}
