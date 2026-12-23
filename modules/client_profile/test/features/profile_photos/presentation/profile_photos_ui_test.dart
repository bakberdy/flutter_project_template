// The avatar actions on the own profile on the real bloc, use cases,
// repository and sample data source, with the device picker faked, in the
// Profile tab composition (`OwnProfileHost`).
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/account_header.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show AppPickedFile, sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../own_profile/support/own_profile_host.dart';
import '../../own_profile/support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

SampleAccountState get _account => sl<SampleAccountState>();

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  bool avatar = false,
  Locale locale = const Locale('en'),
  Size size = const Size(360, 1200),
  void Function(FakePhotoSelectionRepository selector)? picker,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: _owner);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  if (avatar) _account.avatarUrl = 'https://cdn.fake.test/avatar.jpg';
  picker?.call(sl<FakePhotoSelectionRepository>());
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute, ...clientProfileOverlayRoutes],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: size,
    wrap: (app) => ProfileEditorHost(child: app),
  );
}

AccountHeader _header(WidgetTester tester) =>
    tester.widget<AccountHeader>(find.byType(AccountHeader));

Finder _change() => find.widgetWithText(DsButton, _l10n.photoChange);

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(_change());
  await settleClient(tester);
}

AppPickedFile _file({int size = 2048, String type = 'image/jpeg'}) =>
    AppPickedFile(
      bytes: List<int>.filled(size, 1),
      filename: 'p',
      sourcePath: '/tmp/p',
      contentType: type,
    );

int _calls(String op) => FakeCallControl.instance.calls(op);

void main() {
  group('the change button', () {
    testWidgets('opens the sheet: library and camera', (tester) async {
      await _pump(tester);
      await _openSheet(tester);
      expect(find.text(_l10n.photoSheetAvatarTitle), findsOneWidget);
      expect(find.text(_l10n.photoFromLibrary), findsOneWidget);
      expect(find.text(_l10n.photoFromCamera), findsOneWidget);
      expect(find.text(_l10n.photoRemove), findsNothing);
      expect(sl<FakePhotoSelectionRepository>().openedCount, 0);
    });

    testWidgets('with a photo the sheet offers Remove as well', (tester) async {
      await _pump(tester, avatar: true);
      await _openSheet(tester);
      expect(find.text(_l10n.photoRemove), findsOneWidget);
    });
  });

  group('in Russian and Kazakh', () {
    for (final locale in const [Locale('ru'), Locale('kk')]) {
      testWidgets('the avatar sheet in ${locale.languageCode}', (tester) async {
        await _pump(tester, avatar: true, locale: locale);
        await _openSheet(tester);
        expect(find.text(_l10n.photoSheetAvatarTitle), findsOneWidget);
        expect(find.text(_l10n.photoFromLibrary), findsOneWidget);
        expect(find.text(_l10n.photoFromCamera), findsOneWidget);
        expect(find.text(_l10n.photoRemove), findsOneWidget);
      });
    }
  });

  group('change', () {
    for (final (label, source) in [
      (
        (ClientProfileLocalizations l10n) => l10n.photoFromLibrary,
        PhotoSource.library,
      ),
      (
        (ClientProfileLocalizations l10n) => l10n.photoFromCamera,
        PhotoSource.camera,
      ),
    ]) {
      testWidgets('a new avatar from the ${source.name} is stored and told', (
        tester,
      ) async {
        await _pump(tester);
        await _openSheet(tester);
        await tester.tap(find.text(label(_l10n)));
        await settleClient(tester);
        expect(sl<FakePhotoSelectionRepository>().sources, [source]);
        expect(_account.avatarUrl, isNotNull);
        expect(sl<InMemoryAvatarFiles>().stored, hasLength(2048));
        expect(findSnackbarText(_l10n.photoUpdated), findsOneWidget);
        // The profile reloaded with the new photo.
        expect(_calls(SampleOwnProfileRemoteDataSource.getOp), 2);
      });
    }

    testWidgets('a new avatar replaces the previous one', (tester) async {
      await _pump(tester, avatar: true);
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoFromLibrary));
      await settleClient(tester);
      expect(_account.avatarUrl, startsWith('https://avatars.test/'));
    });

    testWidgets('closing the picker changes nothing and tells nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        picker: (selector) => selector.next = FakePhotoChoice.cancelled,
      );
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoFromLibrary));
      await settleClient(tester);
      expect(_calls(SampleProfilePhotosRemoteDataSource.uploadOp), 0);
      expect(findSnackbar(), findsNothing);
      expect(_account.avatarUrl, isNull);
    });
  });

  group('a change that fails keeps the previous photo and says why', () {
    Future<void> change(WidgetTester tester) async {
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoFromLibrary));
      await settleClient(tester);
    }

    testWidgets('a file over 10 MB: size shown, nothing sent', (tester) async {
      await _pump(
        tester,
        avatar: true,
        picker: (selector) => selector.file = _file(size: 10 * 1024 * 1024 + 1),
      );
      await change(tester);
      expect(findSnackbarText(_l10n.photoErrorTooLarge), findsOneWidget);
      expect(_calls(SampleProfilePhotosRemoteDataSource.uploadOp), 0);
      expect(_account.avatarUrl, 'https://cdn.fake.test/avatar.jpg');
    });

    testWidgets('a format other than JPEG, PNG or HEIC', (tester) async {
      await _pump(
        tester,
        avatar: true,
        picker: (selector) => selector.file = _file(type: 'image/gif'),
      );
      await change(tester);
      expect(findSnackbarText(_l10n.photoErrorFormat), findsOneWidget);
      expect(_calls(SampleProfilePhotosRemoteDataSource.uploadOp), 0);
    });

    testWidgets('the data source refuses the size (MEDIA_TOO_LARGE)', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        SampleProfilePhotosRemoteDataSource.uploadOp,
        statusCode: 413,
        errorCode: 'MEDIA_TOO_LARGE',
      );
      await change(tester);
      expect(findSnackbarText(_l10n.photoErrorTooLarge), findsOneWidget);
      expect(_account.avatarUrl, 'https://cdn.fake.test/avatar.jpg');
    });

    testWidgets('the data source cannot read the file (MEDIA_UNREADABLE)', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        SampleProfilePhotosRemoteDataSource.uploadOp,
        statusCode: 422,
        errorCode: 'MEDIA_UNREADABLE',
      );
      await change(tester);
      expect(findSnackbarText(_l10n.photoErrorFormat), findsOneWidget);
      expect(_account.avatarUrl, 'https://cdn.fake.test/avatar.jpg');
    });

    testWidgets('no network: a snackbar, the previous avatar stays', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNextOffline(
        SampleProfilePhotosRemoteDataSource.uploadOp,
      );
      await change(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(find.text(_l10n.photoUpdated), findsNothing);
      expect(_account.avatarUrl, 'https://cdn.fake.test/avatar.jpg');
    });
  });

  group('the library or the camera is denied', () {
    testWidgets('a full-screen state with Open settings; the profile is '
        'unchanged', (tester) async {
      await _pump(
        tester,
        picker: (selector) => selector.next = FakePhotoChoice.accessDenied,
      );
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoFromCamera));
      await settleClient(tester);
      expect(find.text(_l10n.photoAccessTitle), findsWidgets);
      expect(find.text(_l10n.photoAccessDescription), findsOneWidget);
      await tester.tap(
        find.widgetWithText(DsButton, _l10n.photoAccessOpenSettings),
      );
      await settleClient(tester);
      expect(sl<FakeAppSettingsRepository>().opened, 1);
      await tester.tap(find.widgetWithText(DsButton, _l10n.dismiss));
      await settleClient(tester);
      expect(find.text(_l10n.photoAccessDescription), findsNothing);
      expect(_account.avatarUrl, isNull);
    });
  });

  group('remove', () {
    testWidgets('the avatar goes at once without a confirmation', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      expect(_header(tester).avatar, isNotNull);
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoRemove));
      await settleClient(tester);
      expect(find.byType(DsAlert), findsNothing);
      expect(findSnackbarText(_l10n.photoRemoved), findsOneWidget);
      expect(_account.avatarUrl, isNull);
      expect(_header(tester).avatar, isNull, reason: 'initials show');
    });

    testWidgets('a failed removal brings the photo back and says why', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        SampleProfilePhotosRemoteDataSource.removeOp,
      );
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoRemove));
      await settleClient(tester);
      expect(find.text(_l10n.photoRemoved), findsNothing);
      expect(findSnackbar(), findsOneWidget);
      expect(_account.avatarUrl, 'https://cdn.fake.test/avatar.jpg');
      expect(_header(tester).avatar, isNotNull);
    });
  });

  group('loading shows on the button that started the upload', () {
    Future<void> start(WidgetTester tester) async {
      await _openSheet(tester);
      await tester.tap(find.text(_l10n.photoFromLibrary));
      await tester.pump();
    }

    testWidgets('the button loads while the upload runs, then rests', (
      tester,
    ) async {
      await _pump(tester);
      FakeCallControl.instance.hold(
        SampleProfilePhotosRemoteDataSource.uploadOp,
      );
      await start(tester);
      await tester.pump(const Duration(milliseconds: 50));
      expect(findLoadingActions(), findsOneWidget);
      expect(tester.widget<DsButton>(_change()).loading, isTrue);
      expect(tester.widget<DsButton>(_change()).onPressed, isNull);
      FakeCallControl.instance.release(
        SampleProfilePhotosRemoteDataSource.uploadOp,
      );
      await settleClient(tester);
      expect(tester.widget<DsButton>(_change()).loading, isFalse);
      expect(_account.avatarUrl, isNotNull);
    });

    testWidgets('a failed upload ends the loading state too', (tester) async {
      await _pump(tester);
      FakeCallControl.instance
        ..hold(SampleProfilePhotosRemoteDataSource.uploadOp)
        ..failNext(SampleProfilePhotosRemoteDataSource.uploadOp);
      await start(tester);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<DsButton>(_change()).loading, isTrue);
      FakeCallControl.instance.release(
        SampleProfilePhotosRemoteDataSource.uploadOp,
      );
      await settleClient(tester);
      expect(tester.widget<DsButton>(_change()).loading, isFalse);
      expect(_account.avatarUrl, isNull);
    });
  });

  group('layout', () {
    testClientLayouts('the sheet and the upload state', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _owner);
      addTearDown(env.dispose);
      _account
        ..displayName = 'Aliya-Gulnara Zhaksylykova-Bekmuratkyzy'
        ..avatarUrl = 'https://cdn.fake.test/avatar.jpg';
      await layout.pump(
        tester,
        routes: [ownProfileHostRoute, ...clientProfileOverlayRoutes],
        path: OwnProfileTestPaths.host,
        wrap: (app) => ProfileEditorHost(child: app),
      );
      await tester.tap(find.byType(DsButton).first);
      await settleClient(tester);
      expect(find.byType(DsListAction), findsNWidgets(3));
    });
  });
}
