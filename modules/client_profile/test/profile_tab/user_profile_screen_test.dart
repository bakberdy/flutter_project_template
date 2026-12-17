import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/profile_tab/presentation/screens/user_profile_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/package_assets.dart';

class _MockUserProfileBloc extends Mock implements UserProfileBloc {}

class _MockOwnProfileBloc extends Mock implements OwnProfileBloc {}

class _MockProfilePhotosBloc extends Mock implements ProfilePhotosBloc {}

class _MockSummaryBloc extends Mock implements RequestsSummaryBloc {}

_MockSummaryBloc _summaryBloc() {
  final bloc = _MockSummaryBloc();
  when(() => bloc.state).thenReturn(const RequestsSummaryState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

_MockProfilePhotosBloc _photosBloc() {
  final bloc = _MockProfilePhotosBloc();
  when(() => bloc.state).thenReturn(const ProfilePhotosState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

class _MockGetOwnProfileUseCase extends Mock implements GetOwnProfileUseCase {}

const _loaded = OwnProfile(
  displayName: 'Aida Nur',
  interests: ['Hiking'],
  languages: ['ru'],
  city: 'Almaty',
  monthsOnPlatform: 3,
  isCommercial: false,
  eventsCreated: 0,
  eventsAttended: 0,
  reliability: OwnReliability(confirmationsCounted: 0),
);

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
/// [own] replaces the loaded own profile; with [registerDi] the tab is built
/// through `wrappedRoute` and the container, after [registerDi] ran.
Future<ClientTestRouter> _pumpTab(
  WidgetTester tester, {
  OwnProfileBloc? own,
  Size size = const Size(600, 3000),
  Future<void> Function()? registerDi,
}) async {
  final env = await ClientFakeEnvironment.create();
  addTearDown(env.dispose);
  await registerDi?.call();
  final shownOwn = own ?? _loadedOwnProfileBloc();
  NamedRouteDef page(String name, String path) => NamedRouteDef(
    name: name,
    path: path,
    builder: (context, data) => const SizedBox.shrink(),
  );
  final shell = await pumpClientRoutes(
    tester,
    size: size,
    path: '/profile-tab',
    routes: [
      NamedRouteDef(
        name: UserProfileRoute.name,
        path: '/profile-tab',
        builder: (context, data) => registerDi != null
            ? BlocProvider<UserProfileBloc>.value(
                value: _userProfileBloc(),
                child: Builder(
                  builder: (context) =>
                      const UserProfileScreen().wrappedRoute(context),
                ),
              )
            : MultiBlocProvider(
                providers: [
                  BlocProvider<UserProfileBloc>.value(
                    value: _userProfileBloc(),
                  ),
                  BlocProvider<OwnProfileBloc>.value(value: shownOwn),
                  BlocProvider<ProfilePhotosBloc>.value(
                    value: _photosBloc(),
                  ),
                  BlocProvider<RequestsSummaryBloc>.value(
                    value: _summaryBloc(),
                  ),
                ],
                child: const UserProfileScreen(),
              ),
      ),
      page('ProfileEditorRoute', '/editor'),
      page('SettingsRoute', '/settings'),
      page('AppearanceRoute', '/appearance'),
      page('LocaleRoute', '/locale'),
      page('SessionsRoute', '/devices'),
      page('MyRequestsRoute', ClientProfilePaths.myRequests),
      page('NotificationSettingsRoute', ClientNotificationsPaths.settings),
    ],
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
    testWidgets('Edit and Settings open their pages', (tester) async {
      final shell = await _pumpTab(tester);

      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Settings').first);
      await tester.pump();

      expect(shell.pushedPaths, ['/editor', '/settings']);
    });

    testWidgets('My requests opens its page', (tester) async {
      final shell = await _pumpTab(tester);

      await tester.ensureVisible(find.text('My requests'));
      await tester.tap(find.text('My requests'));
      await tester.pump();

      expect(shell.pushedPaths, [ClientProfilePaths.myRequests]);
    });

    testWidgets('shows the person only: settings are behind the cover action', (
      tester,
    ) async {
      await _pumpTab(tester);

      for (final row in [
        'Notifications and sounds',
        'Appearance',
        'Language',
        'Devices',
        'Log out',
        'I organize commercially',
      ]) {
        expect(find.text(row), findsNothing, reason: row);
      }
    });

    testWidgets('wrappedRoute builds the bloc from DI and starts it', (
      tester,
    ) async {
      final useCase = _MockGetOwnProfileUseCase();
      registerFallbackValue(const NoParams());
      when(() => useCase(any()))
          .thenAnswer((_) async => const Right<Failure, OwnProfile>(_loaded));
      Future<void> registerDi() async {
        // The fake environment registered the real blocs; the test swaps them.
        await GetIt.instance.unregister<OwnProfileBloc>();
        await GetIt.instance.unregister<ProfilePhotosBloc>();
        await GetIt.instance.unregister<RequestsSummaryBloc>();
        GetIt.instance.registerFactory<OwnProfileBloc>(
          () => OwnProfileBloc(useCase, OwnProfileChanges()),
        );
        GetIt.instance.registerFactory<ProfilePhotosBloc>(_photosBloc);
        GetIt.instance.registerFactory<RequestsSummaryBloc>(_summaryBloc);
      }

      await _pumpTab(tester, registerDi: registerDi);

      verify(() => useCase(any())).called(1);
      expect(find.text('Aida Nur'), findsOneWidget);
    });
  });
}
