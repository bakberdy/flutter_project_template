import 'package:client_auth/client_auth.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

void main() {
  usePackageAssets();

  late _MockAppUpdateBloc update;

  setUp(() {
    update = _MockAppUpdateBloc();
    when(() => update.state).thenReturn(
      const AppUpdateState(
        update: AppUpdate.mandatory(storeUrl: 'https://apps.example/app'),
      ),
    );
    when(() => update.stream).thenAnswer((_) => const Stream.empty());
    when(() => update.close()).thenAnswer((_) async {});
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

  Widget mandatory(Widget child) => BlocProvider<AppUpdateBloc>.value(
    value: update,
    child: MandatoryUpdateOverlay(child: child),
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

  group('MandatoryUpdateOverlay accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester, mandatory);
      expect(find.text('Update'), findsOneWidget);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      await atDoubleTextOnPhoneWidth(tester, mandatory);

      expect(tester.takeException(), isNull);
    });
  });
}
