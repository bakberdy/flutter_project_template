// The account rows of Settings open the pages of other modules by path and
// the legal documents.
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

void main() {
  final rows = <String, String>{
    'Devices': ClientProfilePaths.devices,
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
