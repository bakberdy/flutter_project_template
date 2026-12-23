import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/register_app_objects.dart';

/// Whatever ends the use of the app by a person, their profile photo goes with
/// them: the picture in memory and the photo files.
const _en = Locale('en');

final Uri _address = Uri.parse('https://avatars.test/avatar-1.jpg');

/// The server of the photos: answers every request with the same picture.
class _PhotoServer extends Fake implements HttpClient {
  _PhotoServer(this._picture);

  final Uint8List _picture;
  final List<Uri> requested = [];

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requested.add(url);
    return _PhotoRequest(_picture);
  }
}

class _PhotoRequest extends Fake implements HttpClientRequest {
  _PhotoRequest(this._picture);

  final Uint8List _picture;

  @override
  Future<HttpClientResponse> close() async => _PhotoResponse(_picture);
}

class _PhotoResponse extends Fake implements HttpClientResponse {
  _PhotoResponse(this._picture);

  final Uint8List _picture;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _picture.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_picture).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}

void main() {
  late Uint8List picture;
  late ClientProfileLocalizations profile;
  late _PhotoServer server;

  /// The key of the photo in the memory cache.
  late Object photo;

  setUpAll(() async {
    final image = await createTestImage(width: 4, height: 4);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('No PNG');
    picture = data.buffer.asUint8List();
    profile = await ClientProfileLocalizations.delegate.load(_en);
  });

  /// Opens the profile of a signed-in user whose photo is loaded, on a device
  /// that also has a photo file, and runs [leave].
  void testPhoto(
    String description,
    Future<void> Function(WidgetTester tester, ClientAppHandle app) leave,
  ) => testWidgets(description, (tester) async {
    server = _PhotoServer(picture);
    debugNetworkImageHttpClientProvider = () => server;
    try {
      final l10n = await ClientAppLocalizations.delegate.load(_en);
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        viewer: const ClientViewer.signedIn(),
        seed: (_) async => sl<SampleAccountState>().avatarUrl = '$_address',
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      await settleApp(tester);
      final shown = tester.widget<Image>(
        find.descendant(
          of: find.byType(DsAvatar),
          matching: find.byType(Image),
        ),
      );
      photo = await shown.image.obtainKey(ImageConfiguration.empty);
      sl<FakeProfilePhotoLocalDataSource>().files.add('image_picker_1.jpg');
      expect(imageCache.statusForKey(photo).keepAlive, isTrue);
      expect(server.requested, [_address]);

      await leave(tester, app);
    } finally {
      debugNetworkImageHttpClientProvider = null;
      // The cache outlives a test: the next one loads the photo itself.
      imageCache
        ..clear()
        ..clearLiveImages();
    }
  });

  void expectNoPhoto() {
    expect(imageCache.statusForKey(photo).untracked, isTrue);
    expect(sl<FakeProfilePhotoLocalDataSource>().files, isEmpty);
    // The screen that closes does not load it once more.
    expect(server.requested, [_address]);
  }

  testPhoto('goes at a log-out', (tester, app) async {
    await signOutThroughTheApp(tester);

    expect(app.shows('HomeTabRoute'), isTrue);
    expectNoPhoto();
  });

  testPhoto('goes when an account deletion is requested', (tester, app) async {
    tester
        .element(find.byType(Navigator).first)
        .read<NavigationBloc>()
        .add(NavigationEvent.accountDeletionRequested(DateTime(2027)));
    await settleApp(tester, seconds: 3);

    expectNoPhoto();
  });

  testPhoto('goes when the session expired', (tester, app) async {
    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, profile.sessionExpiredNotNow);
    await settleApp(tester, seconds: 3);

    expect(app.shows('HomeTabRoute'), isTrue);
    expectNoPhoto();
  });

  testPhoto('goes when the session was revoked', (tester, app) async {
    await endSessionThroughTheApp(tester, errorCode: 'SESSION_REVOKED');
    await tapAlertAction(tester, profile.sessionRevokedOk);
    await settleApp(tester, seconds: 3);

    expect(app.shows('HomeTabRoute'), isTrue);
    expectNoPhoto();
  });

  testPhoto('goes when another account signs in', (tester, app) async {
    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, profile.sessionExpiredSignIn);
    await settleApp(tester);
    await signInThroughTheApp(
      tester,
      account: const ClientViewer.signedIn(userId: 'user-2'),
    );

    expect(app.shows('HomeTabRoute'), isTrue);
    expectNoPhoto();
  });

  testPhoto('a device that cannot delete it does not stop the log-out', (
    tester,
    app,
  ) async {
    sl<FakeProfilePhotoLocalDataSource>().isBroken = true;

    await signOutThroughTheApp(tester);

    expect(app.shows('HomeTabRoute'), isTrue);
    expect(
      await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
      isFalse,
    );
    final l10n = await ClientAppLocalizations.delegate.load(_en);
    await tapMainTab(tester, l10n.mainNavigationProfile);
    expect(find.text(profile.profileWallTitle), findsOneWidget);
  });
}
