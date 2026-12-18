import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:client_profile/src/profile_tab/presentation/widgets/account_entries.dart';
import 'package:client_profile/src/profile_tab/presentation/widgets/app_version_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab: the account page. The header shows who the account is;
/// below it are the entries for editing the profile, the devices, settings,
/// the data export, signing out and deleting the account.
@RoutePage()
class UserProfileScreen extends StatefulWidget implements AutoRouteWrapper {
  const UserProfileScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
      ),
      BlocProvider(create: (context) => context.di<ProfilePhotosBloc>()),
    ],
    child: this,
  );

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = context.router;
    void pushPath(String path) => unawaited(router.pushPath(path));
    return Scaffold(
      // Re-tapping the Profile tab scrolls back to the top.
      body: MainTabScrollToTop(
        controller: _scrollController,
        child: DsRefreshIndicator(
          onRefresh: () => OwnProfileView.refresh(context),
          child: SafeArea(
            bottom: false,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: ProfilePhotosHost(
                    hasPhoto: () =>
                        context
                            .read<OwnProfileBloc>()
                            .state
                            .profile
                            ?.avatarUrl !=
                        null,
                    builder: (context, photos) =>
                        OwnProfileView(photos: photos),
                  ),
                ),
                SliverToBoxAdapter(
                  child: AccountEntries(
                    onEdit: () =>
                        pushPath(ClientProfileNavigationPaths.profileEditor),
                    onDevices: () => pushPath(ClientProfilePaths.devices),
                    onSettings: () => pushPath(ClientPreferencesPaths.settings),
                    onExport: () => pushPath(ClientProfilePaths.dataExport),
                    onDelete: () =>
                        pushPath(ClientProfilePaths.deleteAccountFor()),
                  ),
                ),
                Builder(
                  builder: (context) {
                    final appInfo = context.select<UserProfileBloc, AppInfo?>(
                      (bloc) => bloc.state.appInfo,
                    );
                    final showAppBuildDetails = context
                        .select<UserProfileBloc, bool>(
                          (bloc) => bloc.state.showAppBuildDetails,
                        );
                    return AppVersionView(
                      version: appInfo?.version,
                      buildNumber: appInfo?.buildNumber,
                      appName: appInfo?.appName,
                      packageName: appInfo?.packageName,
                      showBuildDetails: showAppBuildDetails,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
