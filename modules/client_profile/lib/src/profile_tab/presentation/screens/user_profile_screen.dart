import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/profile_photo.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:client_profile/src/profile_tab/presentation/widgets/app_version_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab: the own profile. Everything a person sets up is behind
/// the Settings action in the header.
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

  /// The avatar on the profile now shown.
  static ProfilePhoto? _photoOf(BuildContext context) {
    final image = context.read<OwnProfileBloc>().state.profile?.avatar;
    return image == null
        ? null
        : ProfilePhoto(
            url: image.url,
            mediaId: image.mediaId,
            altText: image.altText,
          );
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
          // The cover art stays put while the page is pulled; the spinner
          // slides out of its bottom edge.
          edgeOffset: ProfileHeader.coverExtent(
            MediaQuery.sizeOf(context).width,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ProfilePhotosHost(
                  photoOf: () => _photoOf(context),
                  builder: (context, photos) => OwnProfileView(
                    onSettings: () => pushPath(ClientPreferencesPaths.settings),
                    onEdit: () =>
                        pushPath(ClientProfileNavigationPaths.profileEditor),
                    photos: photos,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _SettingsFallback(
                  onSettings: () => pushPath(ClientPreferencesPaths.settings),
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
    );
  }
}

/// The way to Settings (and so to signing out) while there is no profile
/// header with the Settings action: after the profile failed to load.
class _SettingsFallback extends StatelessWidget {
  const _SettingsFallback({required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final visible = context.select<OwnProfileBloc, bool>(
      (bloc) => bloc.state.profile == null && bloc.state.failure != null,
    );
    if (!visible) return const SizedBox.shrink();
    return DsListView(
      groups: [
        DsListGroup(
          rounded: true,
          children: [
            DsSettingsRow(
              title: context.l10n.profileSettings,
              leadingIcon: DsIcons.settings,
              leadingTone: DsSettingsLeadingTone.primary,
              onTap: onSettings,
            ),
          ],
        ),
      ],
    );
  }
}
