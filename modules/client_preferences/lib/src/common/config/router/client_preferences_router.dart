import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/screens/legal_document_screen.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/screens/legal_documents_screen.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/settings_screen.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/user_preferences_appearance_screen.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/user_preferences_locale_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/shared.dart';

part 'client_preferences_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientPreferencesRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientPreferencesRoutes,
    ...clientPreferencesLegalRoutes,
  ];
}

/// Over the whole app, opened by path: the legal documents, for a guest as
/// well (BRQ-14 S2.4).
final List<AutoRoute> clientPreferencesLegalRoutes = [
  AutoRoute(
    page: LegalDocumentsRoute.page,
    path: ClientPreferencesPaths.legalDocuments,
  ),
  AutoRoute(
    page: LegalDocumentRoute.page,
    path: ClientPreferencesPaths.legalDocument,
  ),
];

/// Inside the Profile tab.
final List<AutoRoute> clientPreferencesRoutes = [
  AutoRoute(
    page: SettingsRoute.page,
    path: ClientPreferencesPaths.settings,
  ),
  AutoRoute(
    page: UserPreferencesAppearanceRoute.page,
    path: ClientPreferencesPaths.appearance,
  ),
  AutoRoute(
    page: UserPreferencesLocaleRoute.page,
    path: ClientPreferencesPaths.locale,
  ),
];
