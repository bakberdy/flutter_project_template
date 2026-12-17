/// Contracts shared by the Web Admin modules (`admin_*`, `apps/admin_app`).
/// The mobile client does not import this library.
library;

export 'src/common/navigation/paths/admin_analytics_paths.dart';
export 'src/common/navigation/paths/admin_compliance_paths.dart';
export 'src/common/navigation/paths/admin_events_paths.dart';
export 'src/common/navigation/paths/admin_moderation_paths.dart';
export 'src/common/navigation/paths/admin_path_opener.dart';
export 'src/common/navigation/paths/admin_users_paths.dart';
export 'src/features/admin/domain/contracts/admin_current_staff.dart';
export 'src/features/admin/domain/contracts/admin_section.dart';
export 'src/features/admin/domain/contracts/admin_section_badges.dart';
export 'src/features/admin/domain/contracts/admin_staff_role.dart';
export 'src/features/admin/domain/contracts/admin_staff_session_contract.dart';
export 'src/features/admin/domain/contracts/admin_unsaved_changes.dart';
export 'src/features/admin/presentation/navigation/admin_forbidden_x.dart';
export 'src/features/admin/presentation/navigation/admin_section_screen_route.dart';
