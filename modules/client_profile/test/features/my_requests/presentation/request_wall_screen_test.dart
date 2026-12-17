import 'package:client_profile/src/features/my_requests/presentation/screens/request_wall_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/guest_wall_harness.dart';

void main() {
  usePackageAssets();

  late GuestWallHarness harness;

  setUp(() => harness = GuestWallHarness());

  Future<void> pumpWall(WidgetTester tester, {String locale = 'en'}) =>
      harness.pump(
        tester,
        const RequestWallScreen(requestId: 'r-4'),
        locale: locale,
      );

  testWidgets('shows the wall copy and Back, with no request loaded', (
    tester,
  ) async {
    await pumpWall(tester);

    expect(find.text('Register to open your request'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Already have an account? Sign in'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('r-4'), findsNothing);
  });

  testWidgets('both actions store the request as the pending destination', (
    tester,
  ) async {
    await pumpWall(tester);

    await tester.tap(find.text('Register'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pump();
    await tester.pump();

    verifyInOrder([
      () => harness.writer.write(const PendingDestination.request('r-4')),
      () => harness.router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: SignInMode.register.name),
      ),
      () => harness.writer.write(const PendingDestination.request('r-4')),
      () => harness.router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: SignInMode.signIn.name),
      ),
    ]);
  });

  for (final (locale, title) in [
    ('ru', 'Зарегистрируйтесь, чтобы открыть заявку'),
    ('kk', 'Сұранысты ашу үшін тіркеліңіз'),
  ]) {
    testWidgets('is translated in $locale', (tester) async {
      await pumpWall(tester, locale: locale);

      expect(find.text(title), findsOneWidget);
    });
  }
}
