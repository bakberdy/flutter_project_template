// The own profile is hosted in an app tab (`UserProfileScreen` of
// `lib/src/profile_tab`), whose route needs the tab around it. This is the same
// composition, test-only: the blocs the tab creates, the photo actions, the
// own profile and pull to refresh, behind a route the pump can open. The
// commercial host adds the "I organize commercially" group of
// `CommercialScreen` under it, so a test sees the switch and its label
// together. Edit and Settings go through the router
// like in the app.
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/commercial/presentation/blocs/commercial/commercial_bloc.dart';
import 'package:client_profile/src/features/commercial/presentation/widgets/commercial_status_group.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/profile_photo.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Where the Profile tab sends Edit and Settings (the editor opens for real,
/// Settings is recorded by the shell as an unknown path).
abstract final class OwnProfileTestPaths {
  static const host = '/own-profile-host';
  static const commercial = '/commercial-host';
  static const editor = '/profile-editor-host';
  static const settings = '/settings-host';
}

final NamedRouteDef ownProfileHostRoute = NamedRouteDef(
  name: 'OwnProfileHostRoute',
  path: OwnProfileTestPaths.host,
  builder: (context, data) => const OwnProfileHost().wrappedRoute(context),
);

final NamedRouteDef commercialHostRoute = NamedRouteDef(
  name: 'CommercialHostRoute',
  path: OwnProfileTestPaths.commercial,
  builder: (context, data) =>
      const OwnProfileHost(commercial: true).wrappedRoute(context),
);

/// The Profile tab body (`UserProfileScreen`) without "My requests".
class OwnProfileHost extends StatelessWidget implements AutoRouteWrapper {
  const OwnProfileHost({this.commercial = false, super.key});

  final bool commercial;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
      ),
      BlocProvider(create: (context) => context.di<ProfilePhotosBloc>()),
      BlocProvider(create: (context) => context.di<CommercialBloc>()),
    ],
    child: this,
  );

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
    return Scaffold(
      body: DsRefreshIndicator(
        onRefresh: () => OwnProfileView.refresh(context),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: ProfilePhotosHost(
                photoOf: (kind) => _photoOf(context, kind),
                builder: (context, photos) => OwnProfileView(
                  onSettings: () => context.router.pushPath(
                    OwnProfileTestPaths.settings,
                  ),
                  onEdit: () => context.router.pushPath(
                    OwnProfileTestPaths.editor,
                  ),
                  photos: photos,
                ),
              ),
            ),
            if (commercial)
              const SliverToBoxAdapter(
                child: DsListView(groups: [_CommercialGroup()]),
              ),
          ],
        ),
      ),
    );
  }
}

/// The group, only once the profile is loaded.
class _CommercialGroup extends StatelessWidget implements DsGroupedRow {
  const _CommercialGroup();

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OwnProfileBloc, OwnProfileState>(
        buildWhen: (previous, current) =>
            previous.profile?.isCommercial != current.profile?.isCommercial ||
            previous.profile?.isCommercialSetByModerator !=
                current.profile?.isCommercialSetByModerator ||
            (previous.profile == null) != (current.profile == null),
        builder: (context, state) {
          final profile = state.profile;
          if (profile == null) return const SizedBox.shrink();
          return CommercialStatusGroup(
            isCommercial: profile.isCommercial,
            setByModerator: profile.isCommercialSetByModerator,
          );
        },
      );
}

/// The profile editor as its route does in the app (the screen wraps its own
/// bloc).
final NamedRouteDef profileEditorHostRoute = NamedRouteDef(
  name: 'ProfileEditorHostRoute',
  path: OwnProfileTestPaths.editor,
  builder: (context, data) => const ProfileEditorScreen().wrappedRoute(context),
);
