import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/widgets/my_requests_row.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/profile_photo.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:client_profile/src/profile_tab/presentation/widgets/app_version_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab: the own profile (BRQ-02 S1, S2, S3, S7, S8, AC1, AC3).
/// Everything a person sets up is behind the Settings action on the cover.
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
      BlocProvider(
        create: (context) =>
            context.di<RequestsSummaryBloc>()
              ..add(const RequestsSummaryEvent.started()),
      ),
    ],
    child: InterfaceLanguageListener(
      onChanged: (context, _) => context.read<OwnProfileBloc>().add(
        const OwnProfileEvent.languageChanged(),
      ),
      child: this,
    ),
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

  /// The photo of [kind] on the profile now shown (Story 102.4).
  static ProfilePhoto? _photoOf(BuildContext context, PhotoKind kind) {
    final profile = context.read<OwnProfileBloc>().state.profile;
    final image = switch (kind) {
      PhotoKind.avatar => profile?.avatar,
      PhotoKind.cover => profile?.cover,
    };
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
      // Re-tapping the Profile tab scrolls back to the top (BRQ-01 R18).
      body: MainTabScrollToTop(
        controller: _scrollController,
        child: DsRefreshIndicator(
          onRefresh: () => OwnProfileView.refresh(context),
          // The cover stays put while the page is pulled; the spinner slides
          // out of its bottom edge.
          edgeOffset: ProfileHeader.coverExtent(
            MediaQuery.sizeOf(context).width,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ProfilePhotosHost(
                  photoOf: (kind) => _photoOf(context, kind),
                  builder: (context, photos) => OwnProfileView(
                    onSettings: () => pushPath(ClientPreferencesPaths.settings),
                    onEdit: () =>
                        pushPath(ClientProfileNavigationPaths.profileEditor),
                    requestsRow: MyRequestsRow(
                      onTap: () => pushPath(ClientProfilePaths.myRequests),
                    ),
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

/// The way to Settings (and so to signing out) while there is no profile and
/// no cover with the Settings action: after the profile failed to load.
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
