import 'package:client_profile/src/features/public_profile/presentation/screens/profile_wall_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/guest_wall_harness.dart';

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = RegExp('verif|safe|checked', caseSensitive: false);

void main() {
  usePackageAssets();

  late GuestWallHarness harness;

  setUp(() => harness = GuestWallHarness());

  Future<void> pumpWall(WidgetTester tester, {String locale = 'en'}) => harness
      .pump(tester, const ProfileWallScreen(userId: 'u-9'), locale: locale);

  testWidgets('shows the wall copy, Back and no profile data', (tester) async {
    await pumpWall(tester);

    expect(find.text('Register to open the profile'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Already have an account? Sign in'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(ProfileHeader), findsNothing);
    expect(find.text('u-9'), findsNothing);
  });

  testWidgets(
    'Register stores the profile as the pending destination, then opens '
    'the registration',
    (tester) async {
      await pumpWall(tester);

      await tester.tap(find.text('Register'));
      await tester.pump();
      await tester.pump();

      verifyInOrder([
        () => harness.writer.write(const PendingDestination.profile('u-9')),
        () => harness.router.pushPath<Object?>(
          ClientAuthPaths.signInWith(mode: SignInMode.register.name),
        ),
      ]);
    },
  );

  testWidgets('Sign in stores the same pending destination', (tester) async {
    await pumpWall(tester);

    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pump();
    await tester.pump();

    verifyInOrder([
      () => harness.writer.write(const PendingDestination.profile('u-9')),
      () => harness.router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: SignInMode.signIn.name),
      ),
    ]);
  });

  for (final (locale, title) in [
    ('ru', 'Зарегистрируйтесь, чтобы открыть профиль'),
    ('kk', 'Профильді ашу үшін тіркеліңіз'),
  ]) {
    testWidgets('is translated in $locale', (tester) async {
      await pumpWall(tester, locale: locale);

      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('uses none of the forbidden words', (tester) async {
    await pumpWall(tester);

    final shown = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? '');
    for (final value in shown) {
      expect(value, isNot(contains(_forbidden)), reason: value);
    }
  });
}
