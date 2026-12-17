import 'package:shared/src/features/admin/domain/contracts/admin_staff_role.dart';

/// A section of the admin navigation (BRQ-13 4.2, R11; UX-DR1).
///
/// The shell lists a section only for the roles in [roles]; the server
/// stays the authority, so a `403` from a section is shown as a normal
/// state. Each admin module owns one section and registers its screens in
/// `apps/admin_app` when it is built.
enum AdminSection {
  /// The moderation queue and cases (Epic 202).
  moderation('moderation', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// Users and data-subject requests (Epic 203).
  users('users', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// Event lookup and attendance (Epic 204).
  events('events', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// The place catalog (Epic 205).
  places('places', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// Metrics and users from Kazakhstan (Epic 206); not for Support
  /// (Q-ADMIN-SUPPORT-1).
  metrics('metrics', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
  }),

  /// Logs, legal documents, app configuration (Epic 207) and the data
  /// protection incidents (Epic 208, admin and super admin only: the home of
  /// the section lists the entry for them). Support reads legal versions and
  /// configuration, not the logs.
  compliance('compliance', {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  });

  const AdminSection(this.segment, this.roles);

  /// The path segment of the section under the admin home (`/home/<segment>`).
  final String segment;

  /// The roles that see the section.
  final Set<AdminStaffRole> roles;

  /// Whether [role] sees the section.
  bool isAvailableTo(AdminStaffRole role) => roles.contains(role);

  /// The sections [role] sees, in navigation order.
  static List<AdminSection> forRole(AdminStaffRole role) => [
    for (final section in values)
      if (section.isAvailableTo(role)) section,
  ];

  /// The section with the path [segment], or null.
  static AdminSection? fromSegment(String? segment) {
    for (final section in values) {
      if (section.segment == segment) return section;
    }
    return null;
  }
}
