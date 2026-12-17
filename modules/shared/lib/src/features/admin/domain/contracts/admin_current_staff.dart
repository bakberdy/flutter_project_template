import 'package:equatable/equatable.dart';
import 'package:shared/src/features/admin/domain/contracts/admin_staff_role.dart';

/// The signed-in staff member as other admin modules see it: enough to
/// greet the person and to hide what the role cannot do. The server stays
/// the authority on access (a `403` is a normal state).
final class AdminCurrentStaff extends Equatable {
  const AdminCurrentStaff({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String userId;
  final String email;
  final String displayName;
  final AdminStaffRole role;

  @override
  List<Object?> get props => [userId, email, displayName, role];
}
