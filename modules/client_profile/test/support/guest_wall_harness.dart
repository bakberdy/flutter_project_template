import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockStackRouter extends Mock implements StackRouter {}

class MockPendingIntentWriter extends Mock implements PendingIntentWriter {}

/// The router and the intent writer a guest wall talks to, and a way to show
/// a wall screen in a given locale.
class GuestWallHarness {
  GuestWallHarness() {
    registerFallbackValue(const PendingAction(type: 'fallback'));
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    when(() => writer.write(any())).thenAnswer((_) async {});
  }

  final MockStackRouter router = MockStackRouter();
  final MockPendingIntentWriter writer = MockPendingIntentWriter();

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider<PendingIntentWriter>.value(
        value: writer,
        child: MaterialApp(
          locale: Locale(locale),
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientProfileLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientProfileLocalizations.supportedLocales,
          home: StackRouterScope(
            controller: router,
            stateHash: 0,
            child: screen,
          ),
        ),
      ),
    );
    await tester.pump();
  }
}
