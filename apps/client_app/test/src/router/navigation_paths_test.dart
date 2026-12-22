import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_home/client_home.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientAppRouter router;

  setUp(() {
    router = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        saveIntent: (_) async {},
      ),
    );
  });
  tearDown(() => router.dispose());

  final cases = <String, String>{
    '/home': HomeTabRoute.name,
    '/home/notifications': NotificationsTabRoute.name,
    '/home/profile': UserProfileRoute.name,
    '/home/profile/appearance': UserPreferencesAppearanceRoute.name,
    '/home/profile/locale': UserPreferencesLocaleRoute.name,
    '/devices': SessionsRoute.name,
    '/change-password': ChangePasswordRoute.name,
    '/change-email': ChangeEmailRoute.name,
    '/documents': LegalDocumentsRoute.name,
    '/documents/privacy': LegalDocumentRoute.name,
  };

  for (final MapEntry(key: path, value: routeName) in cases.entries) {
    test('$path resolves to $routeName', () {
      final matches = router.matcher.match(path, includePrefixMatches: true);

      expect(matches, isNotNull);
      expect(matches?.expand((match) => match.flattened).last.name, routeName);
    });
  }
}
