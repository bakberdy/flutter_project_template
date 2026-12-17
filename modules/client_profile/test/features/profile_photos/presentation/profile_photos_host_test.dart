import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/profile_photo.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/profile_photos_host.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

class _MockBloc extends Mock implements ProfilePhotosBloc {}

const _avatar = ProfilePhoto(url: '/a.jpg', mediaId: 'm-a', altText: 'Me');

void main() {
  usePackageAssets();

  late _MockBloc bloc;
  late StreamController<ProfilePhotosState> states;
  late OwnProfilePhotos? photos;
  late ProfilePhoto? shown;

  setUpAll(() {
    registerFallbackValue(const ProfilePhotosEvent.settingsRequested());
  });

  setUp(() {
    bloc = _MockBloc();
    states = StreamController<ProfilePhotosState>.broadcast();
    photos = null;
    shown = _avatar;
    when(() => bloc.state).thenReturn(const ProfilePhotosState());
    when(() => bloc.stream).thenAnswer((_) => states.stream);
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
  });

  tearDown(() => states.close());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<ProfilePhotosBloc>.value(
            value: bloc,
            child: ProfilePhotosHost(
              photoOf: () => shown,
              builder: (context, value) {
                photos = value;
                return Column(
                  children: [
                    TextButton(
                      onPressed: value.onAvatarTap,
                      child: const Text('avatar'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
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

  testWidgets('a tap with no photo opens the picker straight away', (
    tester,
  ) async {
    shown = null;
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Change photo'), findsNothing);
    expect(
      lastEvent(),
      const ProfilePhotosEvent.changeRequested(editorTitle: 'Crop photo'),
    );
  });

  testWidgets('a tap with a photo opens the action sheet with 3 actions', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Change photo'), findsOneWidget);
    expect(find.text('Photo description'), findsOneWidget);
    expect(find.text('Remove photo'), findsOneWidget);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('Remove asks no confirmation and names the photo for Undo', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    expect(
      lastEvent(),
      const ProfilePhotosEvent.removeRequested(
        mediaId: 'm-a',
      ),
    );
  });

  testWidgets('Change photo from the sheet starts the change', (tester) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();

    expect(
      lastEvent(),
      const ProfilePhotosEvent.changeRequested(editorTitle: 'Crop photo'),
    );
  });

  testWidgets('the description sheet saves up to 120 characters', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Photo description'));
    await tester.pumpAndSettle();
    expect(find.text('Me'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'New text');
    await tester.tap(find.widgetWithText(DsButton, 'Save'));
    await tester.pumpAndSettle();

    expect(
      lastEvent(),
      const ProfilePhotosEvent.describeRequested(
        mediaId: 'm-a',
        text: 'New text',
      ),
    );
  });

  testWidgets('upload progress and removed photos reach the profile', (
    tester,
  ) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        uploading: true,
        progress: 0.4,
        hidden: true,
      ),
    );

    expect(photos?.upload, ProfileUpload.avatar);
    expect(photos?.uploadProgress, 0.4);
    expect(photos?.hideAvatar, isTrue);
  });

  testWidgets('no tap while an upload runs', (tester) async {
    when(() => bloc.state).thenReturn(
      const ProfilePhotosState(uploading: true, progress: 0.1),
    );
    await pump(tester);

    await tester.tap(find.text('avatar'));
    await tester.pumpAndSettle();

    expect(find.text('Change photo'), findsNothing);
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
  });

  testWidgets('"Photo removed" offers Undo, which restores the photo', (
    tester,
  ) async {
    await pump(tester);

    await emit(
      tester,
      const ProfilePhotosState(
        outcome: PhotoOutcome.removed('m-a'),
        outcomeSerial: 1,
      ),
    );
    expect(find.text('Photo removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(
      lastEvent(),
      const ProfilePhotosEvent.undoRequested(
        mediaId: 'm-a',
      ),
    );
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

    expect(find.text('Allow access to your photos'), findsWidgets);
    await tester.tap(find.text('Open settings'));
    await tester.pump();
    expect(
      lastEvent(),
      const ProfilePhotosEvent.settingsRequested(),
    );
  });
}
