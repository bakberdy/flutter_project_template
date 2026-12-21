import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/deletion_notice_screen.dart';
import 'package:client_profile/src/features/data_export/presentation/screens/data_export_screen.dart';
import 'package:client_profile/src/features/delete_account/presentation/screens/delete_account_screen.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:client_profile/src/features/profile_photos/presentation/screens/photo_access_denied_screen.dart';
import 'package:client_profile/src/features/profile_tab/presentation/screens/profile_tab_screen.dart';
import 'package:client_profile/src/features/profile_tab/presentation/screens/user_profile_screen.dart';
import 'package:client_profile/src/features/sessions/presentation/screens/sessions_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_profile_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientProfileRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientProfilePublicRoutes,
    ...clientProfileRootRoutes,
    ...clientProfileTabRoutes,
    ...clientProfileOverlayRoutes,
  ];
}

/// Over the whole app, opened by path (`ClientProfilePaths`).
final List<AutoRoute> clientProfilePublicRoutes = [
  AutoRoute(
    page: DataExportRoute.page,
    path: ClientProfilePaths.dataExport,
  ),
  AutoRoute(
    page: DeleteAccountRoute.page,
    path: ClientProfilePaths.deleteAccount,
  ),
  AutoRoute(
    page: SessionsRoute.page,
    path: ClientProfilePaths.devices,
  ),
  // The notice of a pending deletion for a guest, above whatever the guest
  // sees.
  AutoRoute(
    page: DeletionNoticeRoute.page,
    path: ClientProfilePaths.deletionNotice,
  ),
];

final List<AutoRoute> clientProfileRootRoutes = [
  AutoRoute(
    page: AccountRestrictedRoute.page,
    path: ClientProfileNavigationPaths.restricted,
  ),
  AutoRoute(
    page: AccountDeletionRoute.page,
    path: ClientProfileNavigationPaths.deletion,
  ),
];

/// Inside the Profile tab, below its first page.
final List<AutoRoute> clientProfileTabRoutes = [
  AutoRoute(
    page: ProfileEditorRoute.page,
    path: ClientProfileNavigationPaths.profileEditor,
  ),
];

/// Over the whole app, opened by the module itself.
final List<AutoRoute> clientProfileOverlayRoutes = [
  AutoRoute(
    page: PhotoAccessDeniedRoute.page,
    path: ClientProfileNavigationPaths.photoAccessDenied,
    fullscreenDialog: true,
  ),
];
