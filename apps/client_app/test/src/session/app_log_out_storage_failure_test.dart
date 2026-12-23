import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/register_app_objects.dart';

const _en = Locale('en');

/// Whether the Profile tab asks to sign in, as it does for a guest.
Future<bool> _asksToSignIn(WidgetTester tester) async {
  final app = await ClientAppLocalizations.delegate.load(_en);
  final profile = await ClientProfileLocalizations.delegate.load(_en);
  await tapMainTab(tester, app.mainNavigationProfile);
  return find.text(profile.profileWallTitle).evaluate().isNotEmpty;
}

/// A log-out on a device whose secure storage fails ends as every other one:
/// with a guest, now and at every later start.
void main() {
  /// The user the last start showed before it loaded anything.
  User? savedUser;

  /// Starts the app as `main` does: with the user saved on the device.
  Future<ClientAppHandle> start(
    WidgetTester tester, {
    ClientAppHandle? restartOf,
  }) => pumpClientApp(
    tester,
    app: Builder(builder: (_) => App(savedUser: savedUser)),
    registerApp: registerAppObjects,
    viewer: const ClientViewer.signedIn(),
    seed: (_) async {
      final saved = await sl<LoadSavedUserUseCase>()(const NoParams());
      savedUser = saved.getOrElse(() => null);
    },
    restartOf: restartOf,
  );

  Future<ClientAppHandle> logOutOnBrokenStorage(WidgetTester tester) async {
    final app = await start(tester);
    expect(await _asksToSignIn(tester), isFalse);
    app.environment.secureStorage.broken = true;
    await signOutThroughTheApp(tester);
    return app;
  }

  testWidgets('the log-out lands on guest Home', (tester) async {
    final app = await logOutOnBrokenStorage(tester);

    expect(app.shows('HomeTabRoute'), isTrue);
    expect(await _asksToSignIn(tester), isTrue);
  });

  testWidgets('the next start is a guest while the storage still fails', (
    tester,
  ) async {
    final app = await logOutOnBrokenStorage(tester);

    await start(tester, restartOf: app);

    expect(savedUser, isNull);
    expect(await _asksToSignIn(tester), isTrue);
  });

  testWidgets('a start that can delete what was left does, and is a guest', (
    tester,
  ) async {
    final app = await logOutOnBrokenStorage(tester);
    app.environment.secureStorage.broken = false;
    expect(app.environment.secureStorage, isNotEmpty);

    final next = await start(tester, restartOf: app);

    expect(savedUser, isNull);
    expect(await _asksToSignIn(tester), isTrue);
    expect(next.environment.secureStorage, isEmpty);
  });

  testWidgets('a new sign-in after it lasts', (tester) async {
    final app = await logOutOnBrokenStorage(tester);
    app.environment.secureStorage.broken = false;
    await app.open(ClientAuthPaths.signInWith());
    await signInThroughTheApp(tester);
    expect(await _asksToSignIn(tester), isFalse);

    await start(tester, restartOf: app);

    expect(savedUser, isNotNull);
    expect(await _asksToSignIn(tester), isFalse);
  });
}
