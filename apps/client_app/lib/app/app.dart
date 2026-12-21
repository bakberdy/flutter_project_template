import 'package:auto_route/auto_route.dart' show DeepLink;
import 'package:client_app/app/localization/app_localization_config.dart';
import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/session_scope.dart';
import 'package:client_app/src/shell/app_overlays.dart';
import 'package:client_app/src/shell/page_width_limit.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The root of the app: the router, the scopes (outermost first: session,
/// language, update, maintenance, theme) and `MaterialApp.router`. What each
/// scope owns is in its own class; the objects that outlive them are in the
/// container (`registerSessionObjects`).
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = sl<ClientAppRouter>();
    final incomingLinks = sl<IncomingLinks>();
    final routeEntryTransitions = sl<RouteEntryTransitions>();
    return SessionScope(
      child: LocaleScope(
        child: AppUpdateScope(
          child: MaintenanceScope(
            apiClientFactory: sl<ApiClientFactory>(),
            child: AppThemeScope(
              builder: (context, themeMode, child) =>
                  BlocBuilder<LocaleBloc, LocaleState>(
                    builder: (context, localeState) => MaterialApp.router(
                      builder: (context, navigator) => AppOverlays(
                        router: router,
                        incomingLinks: incomingLinks,
                        // The second tap of a double tap never reaches the
                        // page, sheet or dialog the first one opened.
                        child: RouteEntryInputBlocker(
                          transitions: routeEntryTransitions,
                          child: PageWidthLimit(
                            child: navigator ?? const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      debugShowCheckedModeBanner: false,
                      routerConfig: router.config(
                        deepLinkTransformer: (uri) async =>
                            incomingLinks.observe(uri),
                        // A link the router cannot match (every link of the
                        // app: `IncomingLinks` opens it) starts the app
                        // normally.
                        deepLinkBuilder: (link) =>
                            link.isValid ? link : DeepLink.defaultPath,
                        // Nested navigators inherit these: each asks for its
                        // own observers.
                        navigatorObservers: () => [
                          TalkerRouteObserver(context.di<Talker>()),
                          RouteEntryObserver(routeEntryTransitions),
                        ],
                      ),
                      theme: DsTheme.light(),
                      darkTheme: DsTheme.dark(),
                      themeMode: themeMode,
                      localizationsDelegates:
                          AppLocalizationConfig.appLocalizationsDelegates,
                      supportedLocales: AppLocalizationConfig.supportedLocales,
                      locale: switch (localeState.languageCode) {
                        final String languageCode => Locale(languageCode),
                        null => null,
                      },
                      localeResolutionCallback:
                          (deviceLocale, supportedLocales) =>
                              resolveSupportedLocale(
                                deviceLocale,
                                supportedLocales,
                                fallback: AppLocalizationConfig.defaultLocale,
                              ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
