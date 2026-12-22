import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  late PathNavigationHarness harness;

  setUp(() => harness = PathNavigationHarness());

  final accountPaths = <String, String>{
    ClientAuthPaths.changePassword: ChangePasswordRoute.name,
    ClientAuthPaths.changeEmail: ChangeEmailRoute.name,
    ClientProfilePaths.dataExport: DataExportRoute.name,
    ClientProfilePaths.deleteAccount: DeleteAccountRoute.name,
    ClientProfilePaths.devices: SessionsRoute.name,
    ClientNotificationsPaths.settings: NotificationSettingsRoute.name,
  };

  group('an account path', () {
    for (final MapEntry(key: path, value: routeName) in accountPaths.entries) {
      group(path, () {
        test('resolves to $routeName', () {
          expect(harness.match(path).name, routeName);
        });

        test('a signed-in user opens it', () async {
          harness.signedIn = true;

          expect(await harness.navigate(path), isTrue);
          expect(harness.written, isEmpty);
          expect(harness.signInPushed, isFalse);
        });

        test(
          'a guest is signed in first and resumes on the Profile tab',
          () async {
            expect(await harness.navigate(path), isFalse);

            expect(harness.written, [
              const PendingDestination.tab(ClientMainTab.profile),
            ]);
            // The intent is written before the sign-in flow is pushed.
            expect(harness.signInPushedAtWrite, [false]);
            expect(harness.signInPushed, isTrue);
          },
        );
      });
    }

    test('the delete-account reason travels in the path as a primitive', () {
      final match = harness.match(
        ClientProfilePaths.deleteAccountFor(reason: 'other'),
      );

      expect(match.name, DeleteAccountRoute.name);
      expect(match.queryParams.optString('reason'), 'other');
    });
  });

  group('the legal documents', () {
    final documentPath = ClientPreferencesPaths.legalDocumentOf(
      code: 'privacy',
    );

    test('the list resolves and is open to a guest', () async {
      expect(
        harness.match(ClientPreferencesPaths.legalDocuments).name,
        LegalDocumentsRoute.name,
      );
      expect(
        await harness.navigate(ClientPreferencesPaths.legalDocuments),
        isTrue,
      );
      expect(harness.signInPushed, isFalse);
    });

    test('a document keeps its parameters and is open to a guest', () async {
      final match = harness.match(documentPath);

      expect(match.name, LegalDocumentRoute.name);
      expect(match.params.getString('code'), 'privacy');
      expect(await harness.navigate(documentPath), isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });
  });
}
