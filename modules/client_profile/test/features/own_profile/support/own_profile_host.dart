// The own profile is hosted in an app tab (`UserProfileScreen` of
// `lib/src/profile_tab`), whose route needs the tab around it. This is the same
// composition, test-only: the blocs the tab creates, the photo actions, the
// own profile and pull to refresh, behind a route the pump can open. Edit and
// Settings go through the router like in the app.
import 'package:auto_route/auto_route.dart';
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
  static const editor = '/profile-editor-host';
  static const settings = '/settings-host';
}

final NamedRouteDef ownProfileHostRoute = NamedRouteDef(
  name: 'OwnProfileHostRoute',
  path: OwnProfileTestPaths.host,
  builder: (context, data) => const OwnProfileHost().wrappedRoute(context),
);

/// The Profile tab body (`UserProfileScreen`).
class OwnProfileHost extends StatelessWidget implements AutoRouteWrapper {
  const OwnProfileHost({super.key});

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
    return Scaffold(
      body: DsRefreshIndicator(
        onRefresh: () => OwnProfileView.refresh(context),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: ProfilePhotosHost(
                photoOf: () => _photoOf(context),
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
          ],
        ),
      ),
    );
  }
}

/// The profile editor as its route does in the app (the screen wraps its own
/// bloc).
final NamedRouteDef profileEditorHostRoute = NamedRouteDef(
  name: 'ProfileEditorHostRoute',
  path: OwnProfileTestPaths.editor,
  builder: (context, data) => const ProfileEditorScreen().wrappedRoute(context),
);
