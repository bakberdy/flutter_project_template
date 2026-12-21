import 'package:client_auth/client_auth.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';

class _MockMaintenanceBloc extends Mock implements MaintenanceBloc {}

void main() {
  usePackageAssets();

  late _MockMaintenanceBloc maintenance;

  setUp(() {
    maintenance = _MockMaintenanceBloc();
    when(() => maintenance.state).thenReturn(
      MaintenanceState(
        blocking: true,
        window: MaintenanceWindow(
          startsAt: DateTime.utc(2026, 12, 10, 10),
          endsAt: DateTime.utc(2026, 12, 10, 12),
        ),
      ),
    );
    when(() => maintenance.stream).thenAnswer((_) => const Stream.empty());
    when(() => maintenance.close()).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    Widget Function(Widget) overlay,
  ) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
          ClientAuthLocalizations.delegate,
        ],
        supportedLocales: ClientAuthLocalizations.supportedLocales,
        builder: (context, child) => overlay(child ?? const SizedBox()),
        home: const Scaffold(body: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget maintenanceOverlay(Widget child) =>
      BlocProvider<MaintenanceBloc>.value(
        value: maintenance,
        child: MaintenanceOverlay(child: child),
      );

  Future<void> atDoubleTextOnPhoneWidth(
    WidgetTester tester,
    Widget Function(Widget) overlay,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, overlay);
    tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
    await tester.pump();
  }

  group('MaintenanceOverlay accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester, maintenanceOverlay);
      expect(find.text('Try again'), findsOneWidget);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      await atDoubleTextOnPhoneWidth(tester, maintenanceOverlay);

      expect(tester.takeException(), isNull);
    });
  });
}
