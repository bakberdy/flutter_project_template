// The own profile is hosted in an app tab (`UserProfileScreen` of
// `lib/src/profile_tab`), whose route needs the tab around it. This is the same
// composition, test-only: the blocs the tab creates, the photo actions, the
// own profile and pull to refresh, behind a route the pump can open, with a
// button that opens the editor like the entry of the account page does.
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The paths of the hosts.
abstract final class OwnProfileTestPaths {
  static const host = '/own-profile-host';
  static const editor = '/profile-editor-host';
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
                hasPhoto: () =>
                    context.read<OwnProfileBloc>().state.profile?.avatarUrl !=
                    null,
                builder: (context, photos) => OwnProfileView(photos: photos),
              ),
            ),
            SliverToBoxAdapter(
              child: DsButton(
                label: ClientProfileLocalizations.of(
                  context,
                ).accountEditProfile,
                onPressed: () =>
                    context.router.pushPath(OwnProfileTestPaths.editor),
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
