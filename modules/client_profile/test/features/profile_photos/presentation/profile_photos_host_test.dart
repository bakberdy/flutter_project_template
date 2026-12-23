import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart'
    show clientProfileOverlayRoutes;
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/app_settings_not_opened_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/photo_access/photo_access_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/screens/photo_access_denied_screen.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/own_profile_photos.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';

class _MockBloc extends Mock implements ProfilePhotosBloc {}

class _MockSettings extends Mock implements OpenAppSettingsUseCase {}

void main() {
  usePackageAssets();

  late _MockBloc bloc;
  late StreamController<ProfilePhotosState> states;
  late OwnProfilePhotos? photos;
  late bool shown;
  late int changes;
  late _MockSettings settings;

  setUpAll(() {
    registerFallbackValue(const ProfilePhotosEvent.removeRequested());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    bloc = _MockBloc();
    states = StreamController<ProfilePhotosState>.broadcast();
    photos = null;
    shown = true;
    changes = 0;
    settings = _MockSettings();
    when(() => settings(any())).thenAnswer((_) async => const Right(unit));
    when(() => bloc.state).thenReturn(const ProfilePhotosState());
    when(() => bloc.stream).thenAnswer((_) => states.stream);
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
    GetIt.instance
      ..registerFactory<ProfilePhotosBloc>(() => bloc)
      ..registerFactory<PhotoAccessBloc>(() => PhotoAccessBloc(settings));
  });

  tearDown(() async {
    await GetIt.instance.reset();
    await states.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(600, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'PhotosHostRoute',
          path: '/',
          initial: true,
          builder: (context, data) => Scaffold(
            body: ProfilePhotosHost(
              hasPhoto: () => shown,
              onChanged: () => changes++,
              builder: (context, value) {
                photos = value;
                return Column(
                  children: [
                    TextButton(
                      onPressed: value.onChangeTap,
                      child: const Text('avatar'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        ...clientProfileOverlayRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(),
        locale: const Locale('en'),
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, ProfilePhotosState state) async {
    when(() => bloc.state).thenReturn(state);
    states.add(state);
    // Not settled: a Snackbar closes by itself after a few seconds.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  ProfilePhotosEvent lastEvent() =>
      verify(() => bloc.add(captureAny())).captured.last as ProfilePhotosEvent;

  testWidgets('a tap opens the sheet with the library and the camera', (
    tester,
  ) async {
    shown = false;
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Choose from library'), findsOneWidget);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('with a photo the sheet offers Remove as well', (tester) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Remove photo'), findsOneWidget);
  });

  testWidgets('Remove asks no confirmation', (tester) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    expect(lastEvent(), const ProfilePhotosEvent.removeRequested());
  });

  for (final (label, source) in [
    ('Choose from library', PhotoSource.library),
    ('Take a photo', PhotoSource.camera),
  ]) {
    testWidgets('"$label" starts the change from that source', (tester) async {
      await pump(tester);

      await tester.tap(find.text('avatar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(
        lastEvent(),
        ProfilePhotosEvent.changeRequested(
          source: source,
          editorTitle: 'Crop photo',
        ),
      );
    });
  }

  testWidgets('upload progress and removed photos reach the profile', (
    tester,
  ) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        changeButton: ButtonStatus.loading,
        progress: 0.4,
        hidden: true,
      ),
    );

    expect(photos?.changeButton, ButtonStatus.loading);
    expect(photos?.uploadProgress, 0.4);
    expect(photos?.hideAvatar, isTrue);
  });

  testWidgets('no tap while an upload runs', (tester) async {
    when(() => bloc.state).thenReturn(
      const ProfilePhotosState(
        changeButton: ButtonStatus.loading,
        progress: 0.1,
      ),
    );
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Take a photo'), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('"Photo updated" shows after an upload', (tester) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.updated(),
        outcomeSerial: 1,
      ),
    );

    expect(find.text('Photo updated'), findsOneWidget);
    expect(changes, 1);
  });

  testWidgets('"Photo removed" is told in a Snackbar', (tester) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.removed(),
        outcomeSerial: 1,
      ),
    );

    expect(find.text('Photo removed'), findsOneWidget);
    expect(changes, 1);
  });

  testWidgets('a too large photo names the reason and the old one stays', (
    tester,
  ) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.failed(
          PhotoTooLargeFailure(source: 't'),
        ),
        outcomeSerial: 1,
      ),
    );

    expect(
      find.text('The photo is larger than 10 MB. Choose a smaller one.'),
      findsOneWidget,
    );
    expect(changes, 0);
  });

  testWidgets('denied access opens a full-screen state with Open settings', (
    tester,
  ) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.accessDenied(),
        outcomeSerial: 1,
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(PhotoAccessDeniedScreen), findsOneWidget);
    expect(find.text('Allow access'), findsWidgets);
    await tester.tap(find.text('Open settings'));
    await tester.pump();
    verify(() => settings(any())).called(1);

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoAccessDeniedScreen), findsNothing);
  });

  testWidgets('settings that did not open say so', (tester) async {
    when(() => settings(any())).thenAnswer(
      (_) async => const Left(AppSettingsNotOpenedFailure(source: 't')),
    );
    await pump(tester);
    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.accessDenied(),
        outcomeSerial: 1,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining("Couldn't open the settings"), findsOneWidget);
  });

  group('PhotoAccessDeniedScreen accessibility', () {
    Future<void> showDenied(WidgetTester tester) async {
      await emit(
        tester,
        const ProfilePhotosState(
          outcome: PhotoOutcome.accessDenied(),
          outcomeSerial: 1,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PhotoAccessDeniedScreen), findsOneWidget);
    }

    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester);
      await showDenied(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, size: const Size(360, 800));
      await showDenied(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
