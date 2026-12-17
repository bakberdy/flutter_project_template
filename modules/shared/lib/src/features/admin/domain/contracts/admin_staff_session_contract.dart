import 'package:shared/src/features/admin/domain/contracts/admin_current_staff.dart';

/// Read access to the staff session for admin modules (ADMIN-MODULES.md
/// §4). `admin_auth` owns the session and registers the implementation;
/// other modules depend on this contract only.
abstract interface class AdminStaffSessionContract {
  /// The signed-in staff member, or null while nobody is signed in.
  AdminCurrentStaff? get currentStaff;

  /// Emits the new [currentStaff] on every change (sign-in, refresh, end).
  Stream<AdminCurrentStaff?> get currentStaffChanges;
}
