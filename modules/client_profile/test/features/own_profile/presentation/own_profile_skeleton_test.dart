import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/account_header.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_content.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_skeleton.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/own_profile_fixtures.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientProfileLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientProfileLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  usePackageAssets();

  testWidgets('the header shows a phone number grouped like the sign-in '
      'screen does', (tester) async {
    await _pump(
      tester,
      const AccountHeader(name: 'Sam', phoneNumber: '+12025550143'),
    );
    expect(find.text('+1 202 555 0143'), findsOneWidget);
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('has the loaded height at x$scale', (tester) async {
      await _pump(
        tester,
        OwnProfileContent(profile: profile()),
        width: 1200,
        textScale: scale,
      );
      final loaded = tester.getSize(find.byType(OwnProfileContent));

      await _pump(
        tester,
        const OwnProfileSkeleton(),
        width: 1200,
        textScale: scale,
      );
      final skeleton = tester.getSize(find.byType(OwnProfileSkeleton));

      expect(skeleton.width, loaded.width);
      expect(skeleton.height, closeTo(loaded.height, 0.5));
    });
  }
}
