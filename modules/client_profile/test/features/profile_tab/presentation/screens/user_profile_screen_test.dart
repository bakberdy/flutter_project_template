import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_tab/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile_tab/presentation/screens/user_profile_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';

class _MockUserProfileBloc extends Mock implements UserProfileBloc {}

class _MockOwnProfileBloc extends Mock implements OwnProfileBloc {}

class _MockProfilePhotosBloc extends Mock implements ProfilePhotosBloc {}

_MockProfilePhotosBloc _photosBloc() {
  final bloc = _MockProfilePhotosBloc();
  when(() => bloc.state).thenReturn(const ProfilePhotosState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

class _MockGetOwnProfileUseCase extends Mock implements GetOwnProfileUseCase {}

const _loaded = OwnProfile(displayName: 'Aida Nur');

_MockUserProfileBloc _userProfileBloc() {
  final bloc = _MockUserProfileBloc();
  when(() => bloc.state).thenReturn(const UserProfileState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

_MockOwnProfileBloc _loadedOwnProfileBloc() {
  final bloc = _MockOwnProfileBloc();
  when(() => bloc.state).thenReturn(
    const OwnProfileState(status: StateStatus.success(), profile: _loaded),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

/// The Profile tab on a real router: the pages it opens are stubs, so the
/// shell records the path of each (`ClientTestRouter.pushedPaths`).
///
/// The tab is built through `wrappedRoute` and the container. [own] replaces
/// the loaded own profile; [registerDi] replaces the container's blocs.
Future<ClientTestRouter> _pumpTab(
  WidgetTester tester, {
  OwnProfileBloc? own,
  Size size = const Size(600, 3000),
  double textScale = 1,
  Future<void> Function()? registerDi,
}) async {
  final env = await ClientFakeEnvironment.create();
  addTearDown(env.dispose);
  final shownOwn = own ?? _loadedOwnProfileBloc();
  // The fake environment registered the real blocs; the test swaps them.
  final di = GetIt.instance;
  for (final unregister in [
    di.unregister<OwnProfileBloc>,
    di.unregister<ProfilePhotosBloc>,
    di.unregister<UserProfileBloc>,
  ]) {
    await unregister();
  }
  di
    ..registerFactory<OwnProfileBloc>(() => shownOwn)
    ..registerFactory<ProfilePhotosBloc>(_photosBloc)
    ..registerFactory<UserProfileBloc>(_userProfileBloc);
  await registerDi?.call();
  NamedRouteDef page(String name, String path) => NamedRouteDef(
    name: name,
    path: path,
    builder: (context, data) => const SizedBox.shrink(),
  );
  final shell = await pumpClientRoutes(
    tester,
    size: size,
    textScale: textScale,
    path: '/profile-tab',
    routes: [
      NamedRouteDef(
        name: UserProfileRoute.name,
        path: '/profile-tab',
        builder: (context, data) => Builder(
          builder: (context) => const UserProfileScreen().wrappedRoute(context),
        ),
      ),
      page('ProfileEditorRoute', '/editor'),
      page('SettingsRoute', '/${ClientPreferencesPaths.settings}'),
      page('DataExportRoute', ClientProfilePaths.dataExport),
      page('DeleteAccountRoute', ClientProfilePaths.deleteAccount),
      page('AppearanceRoute', '/appearance'),
      page('LocaleRoute', '/locale'),
      page('SessionsRoute', ClientProfilePaths.devices),
      page('ChangeEmailRoute', ClientAuthPaths.changeEmail),
      page('ChangePasswordRoute', ClientAuthPaths.changePassword),
      page('NotificationSettingsRoute', ClientNotificationsPaths.settings),
    ],
    wrap: (app) => ProfileEditorHost(child: app),
  );
  shell.recording = true;
  return shell;
}

void main() {
  usePackageAssets();

  testWidgets('re-tapping the Profile tab scrolls the profile to its top', (
    tester,
  ) async {
    final ownProfile = _MockOwnProfileBloc();
    // The loading state animates for ever, so the test shows the offline one.
    when(() => ownProfile.state).thenReturn(
      const OwnProfileState(
        status: StateStatus.error(NoConnectionFailure(source: 'test')),
      ),
    );
    when(() => ownProfile.stream).thenAnswer((_) => const Stream.empty());
    when(ownProfile.close).thenAnswer((_) async {});
    final shell = await _pumpTab(
      tester,
      own: ownProfile,
      size: const Size(400, 400),
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(position.pixels, greaterThan(0));

    shell.tabReselection.reselect();
    await tester.pumpAndSettle();

    expect(position.pixels, 0);
  });

  group('loaded profile', () {
    for (final (title, path) in [
      ('Edit profile', '/editor'),
      ('Change e-mail address', ClientAuthPaths.changeEmail),
      ('Change password', ClientAuthPaths.changePassword),
      ('Devices', ClientProfilePaths.devices),
      ('Settings', '/${ClientPreferencesPaths.settings}'),
      ('Download my data', ClientProfilePaths.dataExport),
    ]) {
      testWidgets('"$title" opens its page', (tester) async {
        final shell = await _pumpTab(tester);

        await tester.tap(find.text(title));
        await tester.pump();

        expect(shell.pushedPaths, [path]);
      });
    }

    testWidgets('deleting the account opens its page', (tester) async {
      final shell = await _pumpTab(tester);

      await tester.tap(find.text('Delete account'));
      await tester.pump();

      expect(shell.pushedPaths, [ClientProfilePaths.deleteAccountFor()]);
    });

    testWidgets('signing out asks first, then signs out', (tester) async {
      final shell = await _pumpTab(tester);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(shell.signOutRequested, isFalse);
      await tester.tap(find.widgetWithText(DsButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(shell.signOutRequested, isTrue);
    });

    testWidgets('wrappedRoute builds the bloc from DI and starts it', (
      tester,
    ) async {
      final useCase = _MockGetOwnProfileUseCase();
      registerFallbackValue(const NoParams());
      when(() => useCase(any()))
          .thenAnswer((_) async => const Right<Failure, OwnProfile>(_loaded));
      Future<void> registerDi() async {
        await GetIt.instance.unregister<OwnProfileBloc>();
        GetIt.instance.registerFactory<OwnProfileBloc>(
          () => OwnProfileBloc(useCase),
        );
      }

      await _pumpTab(tester, registerDi: registerDi);

      verify(() => useCase(any())).called(1);
      expect(find.text('Aida Nur'), findsOneWidget);
    });
  });

  group('accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await _pumpTab(tester);
      await tester.pumpAndSettle();

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      await _pumpTab(tester, size: const Size(360, 800), textScale: 2);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('windows', () {
    for (final layout in clientWindowLayouts) {
      testWidgets('lays out without overflow [${layout.name}]', (
        tester,
      ) async {
        await _pumpTab(tester, size: layout.size);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  });
}
