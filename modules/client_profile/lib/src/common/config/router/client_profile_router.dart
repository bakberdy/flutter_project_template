import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/deletion_notice_screen.dart';
import 'package:client_profile/src/features/data_export/presentation/screens/data_export_screen.dart';
import 'package:client_profile/src/features/delete_account/presentation/screens/delete_account_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/my_requests_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/request_detail_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/request_wall_screen.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:client_profile/src/features/public_profile/presentation/screens/profile_wall_screen.dart';
import 'package:client_profile/src/features/public_profile/presentation/screens/public_profile_screen.dart';
import 'package:client_profile/src/features/sessions/presentation/screens/sessions_screen.dart';
import 'package:client_profile/src/profile_tab/presentation/screens/commercial_screen.dart';
import 'package:client_profile/src/profile_tab/presentation/screens/user_profile_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_profile_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientProfileRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientProfilePublicRoutes,
    ...clientProfileRootRoutes,
  ];
}

/// Over the whole app, opened by path (`ClientProfilePaths`; Story 102.2,
/// D2).
final List<AutoRoute> clientProfilePublicRoutes = [
  AutoRoute(
    page: PublicProfileRoute.page,
    path: ClientProfilePaths.publicProfile,
  ),
  AutoRoute(
    page: MyRequestsRoute.page,
    path: ClientProfilePaths.myRequests,
  ),
  AutoRoute(
    page: RequestDetailRoute.page,
    path: ClientProfilePaths.requestDetail,
  ),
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
  AutoRoute(
    page: CommercialRoute.page,
    path: ClientProfilePaths.commercial,
  ),
  // The registration walls a guest meets instead of a profile or a request
  // (BRQ-01 S11).
  AutoRoute(
    page: ProfileWallRoute.page,
    path: ClientProfilePaths.profileWall,
  ),
  AutoRoute(
    page: RequestWallRoute.page,
    path: ClientProfilePaths.requestWall,
  ),
  // The notice of a pending deletion for a guest, above whatever the guest
  // sees (BRQ-01 A19).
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
