import 'package:auto_route/auto_route.dart' show DeepLink;
import 'package:client_app/app/localization/app_localization_config.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_app/src/session/session_scope.dart';
import 'package:client_app/src/shell/app_overlays.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The root of the app: the scopes (outermost first: session with the router,
/// language, update, maintenance, notification badge, theme) and
/// `MaterialApp.router`. What each scope owns is in its own class.
class App extends StatelessWidget {
  const App({this.savedUser, this.links, super.key});

  /// The user saved on the device by the last run.
  final User? savedUser;

  /// The links the app opens; the ones of the brand without a value.
  final LinkRouter? links;

  @override
  Widget build(BuildContext context) {
    final links = this.links ?? LinkRouter.brand();
    return SessionScope(
      savedUser: savedUser,
      builder: (context, router, routeEntryTransitions) => LocaleScope(
        child: AppUpdateScope(
          child: MaintenanceScope(
            child: NotificationBadgeScope(
              child: AppThemeScope(
                builder: (context, themeMode, child) =>
                    BlocBuilder<LocaleBloc, LocaleState>(
                      builder: (context, localeState) => MaterialApp.router(
                        builder: (context, navigator) => AppOverlays(
                          router: router,
                          // The second tap of a double tap never reaches the
                          // page, sheet or dialog the first one opened.
                          child: RouteEntryInputBlocker(
                            transitions: routeEntryTransitions,
                            child: navigator ?? const SizedBox.shrink(),
                          ),
                        ),
                        debugShowCheckedModeBanner: false,
                        routerConfig: router.config(
                          deepLinkTransformer: (uri) async {
                            _openLink(context, links, uri);
                            return uri;
                          },
                          // A link the router cannot match (every link of the
                          // app: the `NavigationBloc` opens it) starts the app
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
                        supportedLocales:
                            AppLocalizationConfig.supportedLocales,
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
      ),
    );
  }

  /// Every link the platform delivers comes here, also the one that starts the
  /// app. A link the app does not know goes to the router only.
  void _openLink(BuildContext context, LinkRouter links, Uri uri) {
    try {
      final path = links.resolve(uri);
      if (path == null) return;
      context.read<NavigationBloc>().add(NavigationEvent.linkOpened(path));
    } on Object catch (error, stackTrace) {
      context.di<Talker>().error('Link not opened', error, stackTrace);
    }
  }
}
