import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockPendingWriter extends Mock implements PendingIntentWriter {}

void main() {
  late ClientAppRouter router;

  setUp(() {
    router = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        isPhoneVerified: () => false,
        pendingWriter: _MockPendingWriter(),
      ),
    );
  });
  tearDown(() => router.dispose());

  final cases = <String, String>{
    '/home': FeedTabRoute.name,
    '/home/my-events': MyEventsTabRoute.name,
    '/home/notifications': NotificationsTabRoute.name,
    '/home/profile': UserProfileRoute.name,
    '/home/profile/appearance': UserPreferencesAppearanceRoute.name,
    '/home/profile/locale': UserPreferencesLocaleRoute.name,
    '/devices': SessionsRoute.name,
    '/commercial': CommercialRoute.name,
    '/documents': LegalDocumentsRoute.name,
    '/documents/privacy_policy/d1': LegalDocumentRoute.name,
  };

  test('the phone verification sits on the root router', () {
    final matches = router.matcher.match(ClientAuthPaths.phoneVerification);

    expect(matches?.first.name, PhoneVerificationWrapperRoute.name);
  });

  for (final MapEntry(key: path, value: routeName) in cases.entries) {
    test('$path resolves to $routeName', () {
      final matches = router.matcher.match(path, includePrefixMatches: true);

      expect(matches, isNotNull);
      expect(matches?.expand((match) => match.flattened).last.name, routeName);
    });
  }
}
