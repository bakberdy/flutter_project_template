// The own profile is hosted in an app tab (`UserProfileScreen` of the feature
// `profile_tab`), whose route needs the tab around it. This is the same
// composition, test-only: the page of the own profile behind a route the pump
// can open, with a button that opens the editor like the entry of the account
// page does. `ProfileEditorHost` goes above both routes, as in the tab:
// `wrap: (app) => ProfileEditorHost(child: app)`.
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/own_profile_presentation.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The paths of the hosts.
abstract final class OwnProfileTestPaths {
  static const host = '/own-profile-host';
  static const editor = '/profile-editor-host';
}

final NamedRouteDef ownProfileHostRoute = NamedRouteDef(
  name: 'OwnProfileHostRoute',
  path: OwnProfileTestPaths.host,
  builder: (context, data) => const OwnProfileHost(),
);

/// The Profile tab body (`UserProfileScreen`).
class OwnProfileHost extends StatelessWidget {
  const OwnProfileHost({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: OwnProfilePage(
      controller: PrimaryScrollController.of(context),
      revision: ProfileEditorHost.savesOf(context),
      slivers: [
        SliverToBoxAdapter(
          child: DsButton(
            label: ClientProfileLocalizations.of(context).accountEditProfile,
            onPressed: () =>
                context.router.pushPath(OwnProfileTestPaths.editor),
          ),
        ),
      ],
    ),
  );
}

/// The profile editor as its route does in the app.
final NamedRouteDef profileEditorHostRoute = NamedRouteDef(
  name: 'ProfileEditorHostRoute',
  path: OwnProfileTestPaths.editor,
  builder: (context, data) => const ProfileEditorScreen(),
);
