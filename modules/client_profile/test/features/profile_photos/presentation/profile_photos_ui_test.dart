// The avatar and cover photo actions on the own profile (BRQ-02 S9, A14,
// A15, A19-A21, R12, R14, AC12, AC16-AC18) on the real bloc, use cases and
// repository with the profile server and the device picker faked, in the
// Profile tab composition (`OwnProfileHost`).
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/photo_action_sheet.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show AppPickedFile, sl;
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../own_profile/support/own_profile_host.dart';
import '../../own_profile/support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

FakeMedia _photo(String id, {String? alt}) =>
    FakeMedia(id: id, url: 'https://cdn.fake.test/$id.jpg', alt: alt);

FakeProfileServer get _server => sl<FakeProfileServer>();

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  bool avatar = false,
  bool cover = false,
  Locale locale = const Locale('en'),
  Size size = const Size(360, 1200),
  void Function(FakePhotoSelector selector)? picker,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: _owner);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  _server.seedOwn(
    avatar: avatar ? _photo('m-avatar', alt: 'Me on a hike') : null,
    cover: cover ? _photo('m-cover') : null,
  );
  picker?.call(sl<FakePhotoSelector>());
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute, profileEditorHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: size,
  );
}

ProfileHeader _header(WidgetTester tester) =>
    tester.widget<ProfileHeader>(find.byType(ProfileHeader));

Finder _avatar() => find.byType(DsAvatar);

/// The cover action button: "Add cover" or "Change cover".
Finder _coverButton(String label) => find.widgetWithText(DsButton, label);

Future<void> _openAvatarSheet(WidgetTester tester) async {
  await tester.tap(_avatar());
  await settleClient(tester);
}

Future<void> _openCoverSheet(WidgetTester tester) async {
  await tester.tap(_coverButton(_l10n.coverChange));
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
  group('the tap on the avatar', () {
    testWidgets('with no photo opens the device picker straight away (AC17)', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(_avatar());
      await settleClient(tester);
      expect(sl<FakePhotoSelector>().opened, [PhotoKind.avatar]);
      expect(find.byType(DsBottomSheet<PhotoAction>), findsNothing);
    });

    testWidgets('with a photo opens the sheet: change, describe, remove', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      await _openAvatarSheet(tester);
      expect(find.text(_l10n.photoSheetAvatarTitle), findsOneWidget);
      expect(find.text(_l10n.photoChange), findsOneWidget);
      expect(find.text(_l10n.photoDescribe), findsOneWidget);
      expect(find.text(_l10n.photoRemove), findsOneWidget);
      expect(sl<FakePhotoSelector>().opened, isEmpty);
    });
  });

  group('the tap on the cover', () {
    testWidgets('with no photo says "Add cover" and opens the picker '
        'straight away', (tester) async {
      await _pump(tester);
      await tester.tap(_coverButton(_l10n.coverAdd));
      await settleClient(tester);
      expect(sl<FakePhotoSelector>().opened, [PhotoKind.cover]);
    });

    testWidgets('with a photo says "Change cover" and opens the cover sheet', (
      tester,
    ) async {
      await _pump(tester, cover: true);
      await _openCoverSheet(tester);
      expect(find.text(_l10n.photoSheetCoverTitle), findsOneWidget);
      expect(find.text(_l10n.coverChange), findsWidgets);
      expect(find.text(_l10n.coverDescribe), findsOneWidget);
      expect(find.text(_l10n.coverRemove), findsOneWidget);
    });
  });

  group('in Russian and Kazakh', () {
    for (final locale in const [Locale('ru'), Locale('kk')]) {
      testWidgets('the avatar sheet in ${locale.languageCode}', (tester) async {
        await _pump(tester, avatar: true, locale: locale);
        await _openAvatarSheet(tester);
        expect(find.text(_l10n.photoSheetAvatarTitle), findsOneWidget);
        expect(find.text(_l10n.photoChange), findsOneWidget);
        expect(find.text(_l10n.photoDescribe), findsOneWidget);
        expect(find.text(_l10n.photoRemove), findsOneWidget);
      });
    }
  });

  group('change', () {
    testWidgets('a new avatar is uploaded, attached and told', (tester) async {
      await _pump(tester, avatar: true);
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoChange));
      await settleClient(tester);
      expect(sl<FakePhotoSelector>().opened, [PhotoKind.avatar]);
      expect(_server.own.avatar?.id, isNot('m-avatar'));
      expect(
        sl<FakeProfilePhotosRemoteDataSource>().received.values.single,
        hasLength(2048),
      );
      expect(findSnackbarText(_l10n.photoUpdated), findsOneWidget);
      // The profile reloaded with the new photo.
      expect(_calls(FakeOwnProfileRemoteDataSource.getOp), 2);
    });

    testWidgets('a new cover is uploaded, attached and told', (tester) async {
      await _pump(tester);
      await tester.tap(_coverButton(_l10n.coverAdd));
      await settleClient(tester);
      expect(_server.own.cover, isNotNull);
      expect(findSnackbarText(_l10n.photoUpdated), findsOneWidget);
      expect(_coverButton(_l10n.coverChange), findsOneWidget);
    });

    testWidgets('closing the picker changes nothing and tells nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        picker: (selector) => selector.next = FakePhotoChoice.cancelled,
      );
      await tester.tap(_avatar());
      await settleClient(tester);
      expect(_calls(FakeProfilePhotosRemoteDataSource.createUploadOp), 0);
      expect(findSnackbar(), findsNothing);
      expect(_server.own.avatar, isNull);
    });
  });

  group('a change that fails keeps the previous photo and says why', () {
    testWidgets('a file over 10 MB (A14, A19, AC16): size shown, nothing '
        'sent', (tester) async {
      await _pump(
        tester,
        avatar: true,
        picker: (selector) => selector.file = _file(size: 10 * 1024 * 1024 + 1),
      );
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoChange));
      await settleClient(tester);
      expect(findSnackbarText(_l10n.photoErrorTooLarge), findsOneWidget);
      expect(_calls(FakeProfilePhotosRemoteDataSource.createUploadOp), 0);
      expect(_server.own.avatar?.id, 'm-avatar');
    });

    testWidgets('a format other than JPEG, PNG or HEIC (A14, A19)', (
      tester,
    ) async {
      await _pump(
        tester,
        cover: true,
        picker: (selector) => selector.file = _file(type: 'image/gif'),
      );
      await _openCoverSheet(tester);
      await tester.tap(find.text(_l10n.coverChange).last);
      await settleClient(tester);
      expect(findSnackbarText(_l10n.photoErrorFormat), findsOneWidget);
      expect(_calls(FakeProfilePhotosRemoteDataSource.createUploadOp), 0);
      expect(_server.own.cover?.id, 'm-cover');
    });

    testWidgets('the server refuses the size (MEDIA_TOO_LARGE)', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        FakeProfilePhotosRemoteDataSource.createUploadOp,
        statusCode: 413,
        errorCode: 'MEDIA_TOO_LARGE',
      );
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoChange));
      await settleClient(tester);
      expect(findSnackbarText(_l10n.photoErrorTooLarge), findsOneWidget);
      expect(_server.own.avatar?.id, 'm-avatar');
    });

    testWidgets('the server cannot read the file (MEDIA_UNREADABLE)', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        FakeProfilePhotosRemoteDataSource.completeUploadOp,
        statusCode: 422,
        errorCode: 'MEDIA_UNREADABLE',
      );
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoChange));
      await settleClient(tester);
      expect(findSnackbarText(_l10n.photoErrorFormat), findsOneWidget);
      expect(_server.own.avatar?.id, 'm-avatar', reason: 'nothing half-saved');
    });

    testWidgets('no network: a snackbar, the previous cover stays', (
      tester,
    ) async {
      await _pump(tester, cover: true);
      FakeCallControl.instance.failNextOffline(
        FakeProfilePhotosRemoteDataSource.createUploadOp,
      );
      await _openCoverSheet(tester);
      await tester.tap(find.text(_l10n.coverChange).last);
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(find.text(_l10n.photoUpdated), findsNothing);
      expect(_server.own.cover?.id, 'm-cover');
    });
  });

  group('the library is denied (A20)', () {
    testWidgets('a full-screen state with Open settings; the profile is '
        'unchanged', (tester) async {
      await _pump(
        tester,
        picker: (selector) => selector.next = FakePhotoChoice.accessDenied,
      );
      await tester.tap(_avatar());
      await settleClient(tester);
      expect(find.text(_l10n.photoAccessTitle), findsWidgets);
      expect(find.text(_l10n.photoAccessDescription), findsOneWidget);
      await tester.tap(
        find.widgetWithText(DsButton, _l10n.photoAccessOpenSettings),
      );
      await settleClient(tester);
      expect(sl<FakeAppSettingsOpener>().opened, 1);
      await tester.tap(find.widgetWithText(DsButton, _l10n.dismiss));
      await settleClient(tester);
      expect(find.text(_l10n.photoAccessDescription), findsNothing);
      expect(_server.own.avatar, isNull);
    });
  });

  group('description (R12)', () {
    Future<void> openDescription(WidgetTester tester) async {
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoDescribe));
      await settleClient(tester);
    }

    Finder field() => find.descendant(
      of: find.byType(DsTextField),
      matching: find.byType(EditableText),
    );

    Finder save() => find.widgetWithText(DsButton, _l10n.photoDescriptionSave);

    testWidgets('a field with the current text, the 120 character rule and '
        'Save', (tester) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      expect(
        tester.widget<EditableText>(field()).controller.text,
        'Me on a hike',
      );
      expect(find.text(_l10n.photoDescriptionHelper(120)), findsOneWidget);
      expect(save(), findsOneWidget);
    });

    testWidgets('the open keyboard leaves no hole between the field and '
        'Save', (tester) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      double gap() =>
          tester.getTopLeft(save()).dy - tester.getBottomLeft(field()).dy;
      final closed = gap();

      tester.view.viewInsets = FakeViewPadding(
        bottom: 200 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await settleClient(tester);

      expect(gap(), closed);
    });

    testWidgets('Save keeps the text on the photo and tells it', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), 'Me at the lake');
      await tester.tap(save());
      await settleClient(tester);
      expect(_server.media['m-avatar']?.alt, 'Me at the lake');
      expect(findSnackbarText(_l10n.photoDescriptionSaved), findsOneWidget);
      expect(find.byType(DsTextField), findsNothing);
    });

    testWidgets('an empty text clears the description', (tester) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), '   ');
      await tester.tap(save());
      await settleClient(tester);
      expect(_server.media['m-avatar']?.alt, isNull);
    });

    testWidgets('the field takes at most 120 characters', (tester) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), 'x' * 200);
      await tester.tap(save());
      await settleClient(tester);
      expect(_server.media['m-avatar']?.alt, hasLength(120));
    });

    testWidgets('a cover description works the same way', (tester) async {
      await _pump(tester, cover: true);
      await _openCoverSheet(tester);
      await tester.tap(find.text(_l10n.coverDescribe));
      await settleClient(tester);
      await tester.enterText(field(), 'Mountains');
      await tester.tap(save());
      await settleClient(tester);
      expect(_server.media['m-cover']?.alt, 'Mountains');
    });

    testWidgets('closing the sheet changes nothing and sends nothing', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), 'Something else');
      // Tap the barrier above the sheet.
      await tester.tapAt(const Offset(180, 20));
      await settleClient(tester);
      expect(find.byType(DsTextField), findsNothing);
      expect(_calls(FakeProfilePhotosRemoteDataSource.setAltTextOp), 0);
      expect(_server.media['m-avatar']?.alt, 'Me on a hike');
    });

    testWidgets('Save shows the loading state, then closes the sheet', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), 'Me at the lake');
      await expectActionLoadsOnItsButton(
        tester,
        button: save(),
        operation: FakeProfilePhotosRemoteDataSource.setAltTextOp,
      );
      expect(find.byType(DsTextField), findsNothing);
      expect(_server.media['m-avatar']?.alt, 'Me at the lake');
    });

    testWidgets('Save shows the loading state; a failure keeps the sheet and '
        'the text', (tester) async {
      await _pump(tester, avatar: true);
      await openDescription(tester);
      await tester.enterText(field(), 'Me at the lake');
      await expectActionLoadsOnItsButton(
        tester,
        button: save(),
        operation: FakeProfilePhotosRemoteDataSource.setAltTextOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(DsTextField), findsOneWidget);
      expect(
        tester.widget<EditableText>(field()).controller.text,
        'Me at the lake',
      );
      expect(_server.media['m-avatar']?.alt, 'Me on a hike');
    });

    testWidgets('a failed save tells the failure', (tester) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        FakeProfilePhotosRemoteDataSource.setAltTextOp,
      );
      await openDescription(tester);
      await tester.enterText(field(), 'Me at the lake');
      await tester.tap(save());
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(find.text(_l10n.photoDescriptionSaved), findsNothing);
      expect(_server.media['m-avatar']?.alt, 'Me on a hike');
    });
  });

  group('remove and undo (S9.5, A15, A21, AC18)', () {
    testWidgets('the avatar goes at once without a confirmation; Undo brings '
        'it back', (tester) async {
      await _pump(tester, avatar: true);
      expect(_header(tester).avatar, isNotNull);
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoRemove));
      await settleClient(tester);
      expect(find.byType(DsAlert), findsNothing);
      expect(findSnackbarText(_l10n.photoRemoved), findsOneWidget);
      expect(find.text(_l10n.photoUndo), findsOneWidget);
      expect(_server.own.avatar, isNull);
      expect(_header(tester).avatar, isNull, reason: 'initials show');
      await tester.tap(find.text(_l10n.photoUndo));
      await settleClient(tester);
      expect(_server.own.avatar?.id, 'm-avatar');
      expect(_header(tester).avatar, isNotNull);
    });

    testWidgets('the cover goes to the mountain relief; Undo restores it', (
      tester,
    ) async {
      await _pump(tester, cover: true);
      expect(_header(tester).cover, isNotNull);
      await _openCoverSheet(tester);
      await tester.tap(find.text(_l10n.coverRemove));
      await settleClient(tester);
      expect(_server.own.cover, isNull);
      expect(_header(tester).cover, isNull);
      expect(find.byType(DsCoverArt), findsOneWidget);
      expect(_coverButton(_l10n.coverAdd), findsOneWidget);
      await tester.tap(find.text(_l10n.photoUndo));
      await settleClient(tester);
      expect(_server.own.cover?.id, 'm-cover');
      expect(_header(tester).cover, isNotNull);
    });

    testWidgets('a failed removal brings the photo back and says why', (
      tester,
    ) async {
      await _pump(tester, avatar: true);
      FakeCallControl.instance.failNext(
        FakeProfilePhotosRemoteDataSource.detachOp,
      );
      await _openAvatarSheet(tester);
      await tester.tap(find.text(_l10n.photoRemove));
      await settleClient(tester);
      expect(find.text(_l10n.photoRemoved), findsNothing);
      expect(findSnackbar(), findsOneWidget);
      expect(_server.own.avatar?.id, 'm-avatar');
      expect(_header(tester).avatar, isNotNull);
    });
  });

  group('loading shows on the control that started the upload', () {
    testWidgets('the avatar while a new one uploads', (tester) async {
      await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _avatar(),
        operation: FakeProfilePhotosRemoteDataSource.createUploadOp,
      );
      expect(_server.own.avatar, isNotNull);
    });

    testWidgets('the avatar while a new one uploads, the upload fails', (
      tester,
    ) async {
      await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _avatar(),
        operation: FakeProfilePhotosRemoteDataSource.createUploadOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_server.own.avatar, isNull);
    });

    testWidgets('the cover button while a new cover uploads', (tester) async {
      await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _coverButton(_l10n.coverAdd),
        operation: FakeProfilePhotosRemoteDataSource.createUploadOp,
      );
      expect(_server.own.cover, isNotNull);
    });

    testWidgets('the cover button while a new cover uploads, it fails', (
      tester,
    ) async {
      await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _coverButton(_l10n.coverAdd),
        operation: FakeProfilePhotosRemoteDataSource.createUploadOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_server.own.cover, isNull);
    });

    testWidgets('the byte upload shows progress on the avatar itself', (
      tester,
    ) async {
      await _pump(tester);
      FakeCallControl.instance.hold(
        FakeProfilePhotosRemoteDataSource.putBytesOp,
      );
      await tester.tap(_avatar());
      await tester.pump(const Duration(milliseconds: 50));
      final avatar = tester.widget<DsAvatar>(_avatar());
      expect(avatar.loading, isTrue);
      expect(findLoadingActions(), findsOneWidget);
      FakeCallControl.instance.release(
        FakeProfilePhotosRemoteDataSource.putBytesOp,
      );
      await settleClient(tester);
      expect(tester.widget<DsAvatar>(_avatar()).loading, isFalse);
    });
  });

  group('layout', () {
    testClientLayouts('the sheets and the upload state', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _owner);
      addTearDown(env.dispose);
      _server.seedOwn(
        displayName: 'Aliya-Gulnara Zhaksylykova-Bekmuratkyzy',
        avatar: _photo('m-avatar', alt: 'Me'),
        cover: _photo('m-cover'),
      );
      await layout.pump(
        tester,
        routes: [ownProfileHostRoute, profileEditorHostRoute],
        path: OwnProfileTestPaths.host,
      );
      await tester.tap(find.byType(DsAvatar));
      await settleClient(tester);
      expect(find.byType(DsListAction), findsNWidgets(3));
      await tester.tap(find.byType(DsListAction).at(1));
      await settleClient(tester);
      expect(find.byType(DsTextField), findsOneWidget);
    });
  });
}
