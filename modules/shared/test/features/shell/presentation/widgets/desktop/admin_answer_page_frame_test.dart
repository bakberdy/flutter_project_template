import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/illustrations/status_illustration.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  Widget page() => AdminAnswerPageFrame(
    child: DsAnswerPage(
      status: DsAnswerPageStatus.error,
      illustration: StatusIllustration.error,
      title: 'Title',
      description: 'Description',
      primaryActionLabel: 'Try again',
      onPrimaryAction: () {},
    ),
  );

  testWidgets('centred in the window, the action under the text', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(1440, 1200), child: page());
    final text = tester.getRect(find.text('Description'));
    final action = tester.getRect(find.byType(DsButton));
    expect(text.center.dx, 720);
    expect(action.center.dx, 720);
    expect(action.top - text.bottom, lessThan(80));
    expect(
      tester.getRect(find.byType(DsAnswerPage)).center.dy,
      closeTo(600, 1),
    );
  });

  testWidgets('a short window scrolls instead of overflowing', (tester) async {
    await pumpShell(tester, size: const Size(1024, 320), child: page());
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(DsButton));
  });
}
