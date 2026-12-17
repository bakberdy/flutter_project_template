// The account rows of Settings open the pages of other modules by path
// (BRQ-02 S4, S6, S7; BRQ-01 A19; BRQ-11 S3), and the legal documents
// (BRQ-14 S2.4).
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

void main() {
  final rows = <String, String>{
    'Commercial activity': ClientProfilePaths.commercial,
    'Devices': ClientProfilePaths.devices,
    'Blocked users': ClientSafetyPaths.blockedUsers,
    'Download my data': ClientProfilePaths.dataExport,
    'Documents and rules': ClientPreferencesPaths.legalDocuments,
  };
  for (final MapEntry(key: row, value: path) in rows.entries) {
    testWidgets('$row opens $path', (tester) async {
      final shell = await pumpPreferences(
        tester,
        const ClientViewer.signedIn(),
      );
      await tester.tap(find.text(row));
      await settleClient(tester);
      expect(shell.pushedPaths, [path]);
    });
  }
}
