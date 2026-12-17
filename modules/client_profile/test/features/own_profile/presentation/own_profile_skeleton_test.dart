import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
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
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
}

void main() {
  usePackageAssets();

  // The test font (Ahem) is much wider than the real one, so the loaded text
  // wraps on a phone only in the test. At 1200 wide every loaded text is one
  // line; the skeleton keeps two description lines, as on a phone, so it is
  // one body line (20) higher than the loaded profile there.
  for (final scale in [1.0, 1.5]) {
    testWidgets('has the loaded height at x$scale (one description line)', (
      tester,
    ) async {
      await _pump(
        tester,
        OwnProfileContent(profile: profile(), onEdit: () {}),
        width: 1200,
        textScale: scale,
      );
      final loaded = tester.getSize(find.byType(OwnProfileContent));
      final bodyLine = tester
          .getSize(find.text('Shown after 5 confirmations. Only you see this.'))
          .height;

      await _pump(
        tester,
        const OwnProfileSkeleton(),
        width: 1200,
        textScale: scale,
      );
      final skeleton = tester.getSize(find.byType(OwnProfileSkeleton));

      expect(skeleton.width, loaded.width);
      expect(skeleton.height, closeTo(loaded.height + bodyLine, 0.5));
    });
  }
}
