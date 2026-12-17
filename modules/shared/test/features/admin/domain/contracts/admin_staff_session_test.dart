import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('two staff values with the same fields are equal', () {
    const first = AdminCurrentStaff(
      userId: 'staff-1',
      email: 'admin@example.test',
      displayName: 'Admin',
      role: AdminStaffRole.admin,
    );
    const same = AdminCurrentStaff(
      userId: 'staff-1',
      email: 'admin@example.test',
      displayName: 'Admin',
      role: AdminStaffRole.admin,
    );
    const otherRole = AdminCurrentStaff(
      userId: 'staff-1',
      email: 'admin@example.test',
      displayName: 'Admin',
      role: AdminStaffRole.support,
    );

    expect(first, same);
    expect(first, isNot(otherRole));
  });

  test('lists the four staff roles', () {
    expect(AdminStaffRole.values, [
      AdminStaffRole.superAdmin,
      AdminStaffRole.admin,
      AdminStaffRole.moderator,
      AdminStaffRole.support,
    ]);
  });
}
