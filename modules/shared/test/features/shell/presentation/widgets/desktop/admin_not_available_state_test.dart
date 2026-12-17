import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  testWidgets('shows the not-available title and description', (tester) async {
    await pumpShell(tester, child: const AdminNotAvailableState());
    await tester.pump();

    expect(find.text('Not available for your role'), findsOneWidget);
    expect(find.textContaining('Ask a super admin'), findsOneWidget);
  });

  group('AdminForbiddenX', () {
    test('a 403 failure is forbidden', () {
      const failure = BackendFailure(
        source: 'test',
        message: 'no',
        details: FailureDetails(statusCode: 403, errorCode: 'FORBIDDEN'),
      );

      expect(failure.isForbidden, isTrue);
    });

    test('other failures are not', () {
      const failure = BackendFailure(
        source: 'test',
        message: 'no',
        details: FailureDetails(statusCode: 500),
      );

      expect(failure.isForbidden, isFalse);
      expect(const NoConnectionFailure(source: 'test').isForbidden, isFalse);
    });
  });
}
